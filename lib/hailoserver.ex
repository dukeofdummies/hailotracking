defmodule HailoServer do
    @moduledoc """
    Responsible for connecting to the Hailo Chip, taking in video frames and returning inferences
    """
  use GenServer

  defstruct [
    :model,
    :parser,
    :target_size,
    :ops,
  ]

  def start_link(model_path) do
    GenServer.start_link(__MODULE__, model_path, name: __MODULE__)
  end

  def infer(input) do
    GenServer.call(__MODULE__, {:infer, input})
  end

  def getmodel() do
    GenServer.call(__MODULE__, {:getmodel})
  end

  def resize_and_pad(image, {h,w}, {target_w, target_h}) do
    #resize will change the image to the target size an add a letterbox to force proper scaling
    size = max(h, w)
    pad_h = div(size - h, 2)
    pad_w = div(size - w, 2)

    padded =
      Evision.copyMakeBorder(
        image,
        pad_h,
        pad_h + rem(size - h, 2),
        pad_w,
        pad_w + rem(size - w, 2),
        Evision.Constant.cv_BORDER_CONSTANT(),
        value: {114, 114, 114}
      )

    Evision.resize(padded, {target_w, target_h})
  end


  #server callbacks
  #TODO make init generic

  @spec init(binary()) ::
          {:error, <<_::152>>}
          | {:ok,
             %HailoServer{
               model: any(),
               ops: [...],
               parser: NxHailo.Parsers.YoloV8,
               target_size: {any(), any()}
             }}
  def init("/priv/yolov8m/yolov8m.hef") do
    classes =
      File.read!(Application.app_dir(:hailotracking, "/priv/yolov8m/yolov8m_classes.json"))
      |> Jason.decode!()
      |> Enum.with_index()
      |> Map.new(fn {v, k} -> {k, v} end)

    {:ok, hailo_model} = NxHailo.load(Application.app_dir(:hailotracking, "/priv/yolov8m/yolov8m.hef"))
    {:ok, %HailoServer{model: hailo_model, parser: NxHailo.Parsers.YoloV8, target_size: {640, 640},
      ops: [classes: classes, key: "yolov8m/yolov8_nms_postprocess"]}}

  end

  def init(model_path) do
    _hailo_model = NxHailo.load(model_path)
    {:error, "parser unrecognized"}
  end

  def handle_call({:infer, input}, _from,
    %HailoServer{model: model, parser: parser, ops: ops, target_size: target_shape } = state) do
      {frame_h, frame_w, _} = Evision.Mat.shape(input)
      input_shape = {frame_h, frame_w}
      padded_image = HailoServer.resize_and_pad(input, input_shape, target_shape)

      input_tensor =
        padded_image
        |> Evision.Mat.to_nx()
        |> Nx.reshape({640, 640, 3})
        |> Nx.backend_transfer()

      {:ok, raw_objects} = NxHailo.infer(model, %{"yolov8m/input_layer1" => input_tensor}, parser, ops)

        #filter out all non-humans, scale to input image size
      detected_objects =
        raw_objects
        |> Enum.filter(&(&1.class_name == "person"))
        |> Enum.reject(&(&1.score < 0.5))
        |> NxHailo.Parsers.YoloV8.postprocess(input_shape)

      {:reply, detected_objects, state}
  end

  def handle_call(:getresolution, _from, %HailoServer{model: model, parser: _parser, ops: _ops, target_size: _target_shape }=state) do
    {:reply, model, state}
  end

  # HailoServer.infer(VideoServer.capture())

end
