--[[ 
    激战CoK世界杯查看赛季单元格
    @author: Awen
    @date: 2020-03-03
 ]]
local FestivalActWorldCupSessionCell = class("FestivalActWorldCupSessionCell", function() return cc.Layer:create() end)

function FestivalActWorldCupSessionCell:create()
    local view = FestivalActWorldCupSessionCell.new()
    Drequire("game.FestivalActivities.FestivalActWorldCupSessionCell_ui"):create(view)
    return view
end

function FestivalActWorldCupSessionCell:refreshCell(info, idx)
    for i,v in ipairs(info or {}) do
        if i == 1 then
            self.ui["m_label" .. i]:setString(string.format("No.%s",v))
        else
            self.ui["m_label" .. i]:setString(v)
        end
    end
end


return FestivalActWorldCupSessionCell