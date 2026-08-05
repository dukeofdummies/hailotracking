defmodule HailoTracking do
  @moduledoc """
  Documentation for `HailoTracking`.
  """

  @doc """
  Hello world.

  ## Examples

      iex> HailoTracking.hello()
      :world

  """
  def run_without_movement() do
    Kino.animate(50, fn _ ->
    mat = VideoServer.capture()
    detected_objects = HailoServer.infer(mat)
    box_of_interest = Yolov8mInference.findboxofinterest(detected_objects)
    # draw the target box, we don't move unless the average is outside this
    frame = YOLODraw.draw_box(mat, CAMControl.get_outer_target())
    frame = YOLODraw.draw_box(frame, CAMControl.get_inner_target())
    # draw the bounding boxes of the detected objects
    frame = YOLODraw.draw_detected_objects(frame, detected_objects, "FPS: #{50}")
    frame = YOLODraw.draw_box(frame, box_of_interest)
    # show what we've drawn in frame
    Evision.Wx.imshow("livevid", frame)
    end)
  end

  def run_with_movement() do
    Kino.animate(50, fn _ ->
    mat = VideoServer.capture()
    detected_objects = HailoServer.infer(mat)
    box_of_interest = Yolov8mInference.findboxofinterest(detected_objects)
    # draw the target box, we don't move unless the average is outside this
    frame = YOLODraw.draw_box(mat, CAMControl.get_outer_target())
    frame = YOLODraw.draw_box(frame, CAMControl.get_inner_target())
    # draw the bounding boxes of the detected objects
    frame = YOLODraw.draw_detected_objects(frame, detected_objects, "FPS: #{50}")
    frame = YOLODraw.draw_box(frame, box_of_interest)
    center = Yolov8mInference.find_center(box_of_interest)
    CAMControl.center_on_target(center)
    # show what we've drawn in frame
    Evision.Wx.imshow("livevid", frame)
    center
    end)
  end
end
