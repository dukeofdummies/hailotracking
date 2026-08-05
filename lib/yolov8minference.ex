defmodule Yolov8mInference do
  def findboxofinterest([]) do
    nil
  end

  def findboxofinterest(detectedobjects) do
    xminnest =
      detectedobjects
      |> Enum.map(&Map.get(&1, :xmin))
      |> Enum.min
    yminnest =
      detectedobjects
      |> Enum.map(&Map.get(&1, :ymin))
      |> Enum.min
    xmaxest =
      detectedobjects
      |> Enum.map(&Map.get(&1, :xmax))
      |> Enum.max
    ymaxest =
      detectedobjects
      |> Enum.map(&Map.get(&1, :ymax))
      |> Enum.max
    %{xmin: xminnest, xmax: xmaxest, ymin: yminnest, ymax: ymaxest, color: "#FFFF00"}
  end

  def find_center(nil) do
    nil
  end

  def find_center(rectangle) do
    [(rectangle.xmin + rectangle.xmax) / 2, (rectangle.ymin + rectangle.ymax) / 2]
  end
end
