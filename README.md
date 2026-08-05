# HailoTracking

This system:
* VideoServer
  * connects to your default camera (set in application.ex)
  * returns a frame of anyone who asks
* HailoServer
  * connects to a hailo chip 
  * uploads yolov9m.hef (TODO: add more models from Hailo)
  * uses a pre-built parser in nx_hailo (TODO: probably make our own or at least move parsers to their own location instead of nx_hailo/lib/models/yolo_v8.ex )
  * takes a frame returns an inference

* hailotracking.exs (main loop)
  * takes the inferences and moves the camera it primarily uses
  * camcontrol.ex everything you need to control the camera and create the rules to control the camera
  * yolodraw.ex everything to draw boxes, very catered to the yolov model hence the name.
  iex --name test@10.5.117.201 --cookie mycookie -S mix
  then load the script and call which you want
  c("lib/hailotracking.exs")

  easiest way to run it on your own PC would be something like
  iex -r lib/hailotracking.exs -S mix

* remoteviewer.livemd, livebook takes the inferences and moves the camera (optional) might be easier when it runs in a different device (the other livebook is their example modified for our needs)

start the hailo node with a name and cookie
iex --name test@10.5.117.201 --cookie mycookie -S mix
start the livebook on your PC
livebook server remoteviewer.livemd
link the livebook to the running node (see livebook for more details)

## Installation

If [available in Hex](https://hex.pm/docs/publish), the package can be installed
by adding `hailoracking` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:hailotracking, "~> 0.1.0"}
  ]
end
```

Documentation can be generated with [ExDoc](https://github.com/elixir-lang/ex_doc)
and published on [HexDocs](https://hexdocs.pm). Once published, the docs can
be found at <https://hexdocs.pm/hailotracking>.

