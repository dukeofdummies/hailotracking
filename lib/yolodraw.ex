defmodule YOLODraw do
  @font_face Evision.Constant.cv_FONT_HERSHEY_SIMPLEX()
  @font_size 0.5
  @stroke_width 2
  @text_padding 5

  def draw_detected_objects(mat, detected_objects, fps_label) do
    {full_height, full_width, _} = Evision.Mat.shape(mat)

    mat = draw_fps(mat, fps_label, full_width, full_height)
    mat = Enum.reduce(detected_objects, mat, &draw_person(&2, &1))
    Enum.reduce(detected_objects, mat, &draw_label(&2, &1))
  end

  defp draw_fps(mat, label, w, h) do
    {{tw, th}, _} = Evision.getTextSize(label, @font_face, 0.7, 1)
    bg_w = tw + 2 * @text_padding
    bg_h = th + 2 * @text_padding

    mat
    |> Evision.rectangle({w - bg_w, h - bg_h}, {w, h}, {255, 0, 0}, thickness: -1)
    |> Evision.putText(label, {w - bg_w + @text_padding, h - @text_padding},
      @font_face, 0.7, {255, 255, 255},
      thickness: 1, lineType: Evision.Constant.cv_LINE_AA()
    )
  end

  def draw_box(mat, nil) do
    mat
  end

  def draw_box(mat, obj) do
    Evision.rectangle(
      mat,
      {obj.xmin, obj.ymin},
      {obj.xmax, obj.ymax},
      hex_to_bgr(obj.color),
      thickness: @stroke_width
    )
  end

  defp draw_person(mat, obj) do
    Evision.rectangle(
      mat,
      {obj.xmin, obj.ymin},
      {obj.xmax, obj.ymax},
      hex_to_bgr("#1900ff"),
      thickness: @stroke_width
    )
  end

  defp draw_label(mat, obj) do
    label = "#{obj.class_name} #{round(obj.score * 100)}%"
    {{tw, th}, baseline} = Evision.getTextSize(label, @font_face, @font_size, 1)

    bg_tl = {obj.xmin, max(obj.ymin - th - 2 * @text_padding - baseline, 0)}
    bg_br = {obj.xmin + tw + 2 * @text_padding, max(obj.ymin - baseline, 0)}

    mat
    |> Evision.rectangle(bg_tl, bg_br, {0, 0, 0}, thickness: -1)
    |> Evision.putText(
      label,
      {obj.xmin + @text_padding, max(obj.ymin - @text_padding - baseline, th + @text_padding)},
      @font_face, @font_size, {255, 255, 255},
      thickness: 1, lineType: Evision.Constant.cv_LINE_AA()
    )
  end
def hex_to_bgr(hex) do
    hex
    |> String.replace_prefix("#", "")
    |> String.to_integer(16)
    |> then(fn c ->
      {Bitwise.band(c, 0xFF), Bitwise.band(Bitwise.bsr(c, 8), 0xFF), Bitwise.band(Bitwise.bsr(c, 16), 0xFF)}
    end)
  end
end
