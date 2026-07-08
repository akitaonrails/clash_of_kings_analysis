-- @Author: yanwei
-- @Date: 2021-03-29 10:43:03
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-29 10:43:03
-- 信物之魂镶嵌Item
local HeroBadgeMountItem = class('HeroBadgeMountItem', cc.Node)

function HeroBadgeMountItem:create()
    local item = HeroBadgeMountItem.new()
    CCBLoadFile('HeroBadgeMountItem', item)
    item:initView()
    return item
end

function HeroBadgeMountItem:initView()
    self.m_selectIdx = -1 --当前选中的下标
    self.m_btnItem:setSwallowsTouches(false)
end

function HeroBadgeMountItem:refreshItem(info, idx, selectIdx)
    self.m_idx = idx
    self:setSelectIdx(selectIdx)
end

function HeroBadgeMountItem:setIdx()
    
end

function HeroBadgeMountItem:setSelectIdx(selectIdx)
    self.m_selectIdx  = selectIdx
    self:refreshSelect()
end

function HeroBadgeMountItem:refreshSelect()
    -- 刷新选中状态
    self.m_selectSpr:setVisible(self.m_selectIdx == self.m_idx)
end

function HeroBadgeMountItem:onClickSelf()
    -- 点击自己
    self:setSelectIdx(self.m_idx)
    gNotifierCenter:trigger(Events.HeroBadgeMountSelectItem, self.m_idx)
end

return HeroBadgeMountItem