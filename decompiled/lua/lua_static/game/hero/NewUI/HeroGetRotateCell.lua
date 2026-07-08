-------------------------------------------- HeroGetRotateCell Start --------------------------------------------
local HeroGetRotateCell = class("HeroGetRotateCell", function()
    return cc.Layer:create()
end)

function HeroGetRotateCell:create(idx)
    local ret = HeroGetRotateCell.new()
    Drequire("game.hero.NewUI.HeroGetRotateCell_ui"):create(ret)
    return ret
end

function HeroGetRotateCell:refreshCell(info , idx)
    dump(info , "HeroGetRotateCell ")
    local itemid = info.itemid
    local itemnum = info.itemnum
    local tempName = getLang(CCCommonUtilsForLua:getPropById(tostring(itemid), "name"))

    --白色   1  c7beb3 199, 190, 179 
    -- 绿色  2  56e578 86, 229, 120
    -- 蓝色  3  4599f8 69, 153, 248
    -- 紫色  4  af49ea 175, 73, 234
    -- 橙色  5  e8771f 232, 119, 31
    -- 金色  6   edd538  237, 213, 56

    local myColor = cc.c3b(34, 107, 47)
    local color = info.color
    if color == "1" then
        myColor = cc.c3b(199, 190, 179)
    elseif color == "2" then
        myColor=(cc.c3b(86, 229, 120))
    elseif color == "3" then
        myColor=(cc.c3b(69, 153, 248))
    elseif color == "4" then
        myColor=(cc.c3b(175, 73, 234))
    elseif color == "5" then
        myColor=(cc.c3b(232, 119, 31))
    elseif color == "6" then
        myColor=(cc.c3b(237, 213, 56))
    end

    self.ui.txt_title:setString(tempName)
    self.ui.txt_num:setColor(myColor)
    self.ui.txt_num:setString("x" .. info.itemnum)
    self.ui.txt_title:setColor(myColor)
end

function HeroGetRotateCell:onEnter()
end

function HeroGetRotateCell:onExit()
end


-------------------------------------------- HeroGetRotateCell End --------------------------------------------

return HeroGetRotateCell