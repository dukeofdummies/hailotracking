defmodule VideoServer do
    @moduledoc """
    responsible for starting the camera feed and returning video frames
    """
  use GenServer

  defstruct [
    :videofeed,

  ]

  def start_link(camera_id) do
    GenServer.start_link(__MODULE__, camera_id, name: __MODULE__)
  end

  def capture() do
    GenServer.call(__MODULE__, :captureframe)
  end

  def getresolution() do
    GenServer.call(__MODULE__, :getresolution)
  end

  defp capture_frame(stream) do
    Evision.VideoCapture.read(stream)
  end

  #server callbacks

  @impl true
  def init(camera_id) do
    stream = Evision.VideoCapture.videoCapture(camera_id)
    cond do
      not Evision.VideoCapture.isOpened(stream) ->
        Evision.VideoCapture.release(stream)
        {:error, "cannot open video stream"}

      not Evision.VideoCapture.grab(stream) ->
        Evision.VideoCapture.release(stream)
        {:error, "cannot grab frames from video stream"}

      true ->
            {:ok, %VideoServer{videofeed: stream}}

    end

  end

  @impl true
  def handle_call(:captureframe, _from, %VideoServer{videofeed: videofeed}) do
    {:reply, capture_frame(videofeed), %VideoServer{videofeed: videofeed}}
  end

  def handle_call(:getresolution, _from, %VideoServer{videofeed: videofeed}) do
    height = videofeed.frame_height
    width = videofeed.frame_width
    {:reply, {width, height}, %VideoServer{videofeed: videofeed}}
  end


  #{:ok, pid} = VideoServer.start_link("/dev/video0")
  #VideoServer.capture()

  # VideoServer.getresolution()


end
