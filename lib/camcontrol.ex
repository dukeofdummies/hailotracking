defmodule CAMControl do
  # 1. Define your cookie (session ID) and url
  @url "https://10.5.117.150/api/config/video/input/0/device/state"
  @manual_cookie "session=3055379344"
  @xrange 640
  @yrange 480
  @minspeed 0.4
  @maxspeed 10

  @target_width 200
  @target_height 140
  @outer_target_square %{
    xmin: trunc(@xrange/2 - (@target_width/2)),
    xmax: trunc(@xrange/2 + (@target_width/2)),
    ymin: trunc(@yrange/2 - (@target_height/2)),
    ymax: trunc(@yrange/2 + (@target_height/2)), color: "#00FF00"}
  @inner_target_square %{
    xmin: trunc(@xrange/2 - (@target_width/2)/3),
    xmax: trunc(@xrange/2 + (@target_width/2)/3),
    ymin: trunc(@yrange/2 - (@target_height/2)/3),
    ymax: trunc(@yrange/2 + (@target_height/2)/3), color: "#00FF00"}

  def center_on_target(nil) do
    nil
  end
  def center_on_target([x,y]) do
    center_pan(x)
    center_tilt(y)
  end

  def center_pan(x) when
    x < @outer_target_square.xmin do
    move_pan(normalize_left(x), "left")
  end
  def center_pan(x) when
    x > @outer_target_square.xmax do
    move_pan(normalize_right(x), "right")
  end
  def center_pan(x) when
    x > @inner_target_square.xmin or x < @inner_target_square.xmax do
    stop_axis("pan")
  end

  def center_tilt(y) when
    y < @outer_target_square.ymin do
    move_tilt(normalize_up(y), "up")
  end
  def center_tilt(y) when
    y > @outer_target_square.ymax do
    move_tilt(normalize_down(y), "down")
  end
  def center_tilt(y) when
    y > @inner_target_square.ymin or y < @inner_target_square.ymax do
    stop_axis("tilt")
  end

  def move_pan(speed, direction) when speed > @maxspeed do
     sendpatch(@maxspeed, direction, "pan")
  end
  def move_pan(speed, direction) when speed > 0 and speed < @maxspeed do
     sendpatch(speed, direction, "pan")
  end

  def move_tilt(speed, direction) when speed > @maxspeed do
    sendpatch(@maxspeed, direction, "tilt")
  end
  def move_tilt(speed, direction) when speed > 0 and speed < @maxspeed do
    sendpatch(speed, direction, "tilt")
  end
  def stop_axis("pan") do
    sendpatch(1, "stop", "pan")
    "stop panning"
  end
  def stop_axis("tilt") do
    sendpatch(1, "stop", "tilt")
  end
  def home_cam() do
    sendpatch("home")
  end

  defp normalize_right(x) do
    normalized = (x - @outer_target_square.xmin) /
      (@outer_target_square.xmax - @outer_target_square.xmin)
    normalized * (@maxspeed - @minspeed) + @minspeed
  end
  defp normalize_left(x) do
    normalized = abs(1 - (x - @outer_target_square.xmin) /
      (@outer_target_square.xmax - @outer_target_square.xmin))
    normalized * (@maxspeed - @minspeed) + @minspeed
  end
  defp normalize_down(y) do
    normalized = (y - @outer_target_square.ymin) /
      (@outer_target_square.ymax - @outer_target_square.ymin)
    normalized * (@maxspeed - @minspeed) + @minspeed
  end
  defp normalize_up(y) do
    normalized = abs(1 - (y - @outer_target_square.ymin) /
      (@outer_target_square.ymax - @outer_target_square.ymin))
    normalized * (@maxspeed - @minspeed) + @minspeed
  end

  defp sendpatch("home") do
    Req.patch!(
      @url,
      headers: [{"cookie", @manual_cookie}],
      json: %{home: %{zoom: true}},
      connect_options: [
        transport_opts: [verify: :verify_none]
      ]
    )
  end

  defp sendpatch(speed, direction, "pan") do
    Req.patch!(
      @url,
      headers: [{"cookie", @manual_cookie}],
      json: %{pan: %{speed_angular: speed, direction: direction}},
      connect_options: [
        transport_opts: [verify: :verify_none]
      ]
    )
  end

  defp sendpatch(speed, direction, "tilt") do
    Req.patch!(
      @url,
      headers: [{"cookie", @manual_cookie}],
      json: %{tilt: %{speed_angular: speed, direction: direction}},
      connect_options: [
        transport_opts: [verify: :verify_none]
      ]
    )
  end

  def get_inner_target(), do: @inner_target_square
  def get_outer_target(), do: @outer_target_square
end
