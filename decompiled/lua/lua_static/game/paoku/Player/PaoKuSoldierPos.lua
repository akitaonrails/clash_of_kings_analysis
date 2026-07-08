local PaoKuSoldierPos = class("PaoKuSoldierPos",
    function()
        return cc.Layer:create()
    end
)
PaoKuSoldierPos.__index = PaoKuSoldierPos

function PaoKuSoldierPos:create(ctrl)
    local ret = PaoKuSoldierPos.new()
    Drequire("game.paoku.Player.PaoKuSoldierPos_ui"):create(ret)
    ret:initView(ctrl)
    return ret
end

function PaoKuSoldierPos:initView(ctrl)
    local array = {}
    local array2 = {}
    for i=1,10 do
        local node = self.ui["m_nodeLine"..i]
        if not node then
            break
        end
        for j=1,10 do
            local pos = self.ui["m_pos"..i.."_"..j]
            if not pos then
                break
            end
            local pos = cc.p(pos:getPosition())
            pos.x = pos.x * 1
            pos.y = pos.y * 1.3
            local temp = {
                pos = pos,
                zIndex = 1
            }
            table.insert(array, temp)
            table.insert(array2, pos)
        end
    end
    table.sort(array2, function(a, b)
        if a.y ~= b.y then
            return a.y > b.y
        end
        return a.x < b.x
    end)
    for index, value in ipairs(array) do
        for index2, value2 in ipairs(array2) do
            if value.pos.x == value2.x and value.pos.y == value2.y then
                value.zIndex = index2
                break
            end
        end
    end
    ctrl:setSoldierPos(array)
end

return PaoKuSoldierPos