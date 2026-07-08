--@author: mm
--@date: 2016-12-26

--class
local PathLine = class{"PathLine"}

function PathLine:create()
    return PathLine.new(0)
end

--fields
PathLine.startPt = nil --ccpoint
PathLine.endPt = nil --ccpoint
PathLine.endY = 0 --int
PathLine.isOpen = false --bool

return PathLine

