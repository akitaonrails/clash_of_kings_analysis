---
--- Created by pengzhou.
--- DateTime: 2018/4/17 上午11:21
---

local BaoZangRewardCell = class("BaoZangRewardCell", function()
    return cc.Layer:create()
end)

function BaoZangRewardCell:create(tbl)
    local view = BaoZangRewardCell.new()
    Drequire("game.brotherhood.BaoZangRewardCell_ui"):create(view, 0)
    if view:initView(tbl) == false then
        return nil
    end
    return view
end

function BaoZangRewardCell:initView(tbl)
    self:setData(tbl)
end

function BaoZangRewardCell:setData(tbl)

    if not tbl.value then
        return
    end

    if CCCommonUtilsForLua:isIosAndroidPad() then
        self:setScale(2)
    end

    self.itemId = tbl.value.id

    if tbl.value.id and self.ui.m_headNode then
        CCCommonUtilsForLua:call("createGoodsIcon", tonumber(tbl.value.id), self.ui.m_headNode, CCSizeMake(65, 65))
    end

    if tbl.value.num and self.ui.m_pNumText then
        self.ui.m_pNumText:setString(tbl.value.num)
        self.ui.m_pNumText:setLocalZOrder(1)
    end
end

function BaoZangRewardCell:isTouched(x, y)
    --Dprint("@@ BaoZangRewardCell:isTouched")
    return isTouchInside(self.ui.m_headBG ,x,y)
end


return BaoZangRewardCell