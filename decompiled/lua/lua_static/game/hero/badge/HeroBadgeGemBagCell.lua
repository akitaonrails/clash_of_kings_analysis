-- @Author: yanwei
-- @Date: 2021-03-30 18:07:40
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-30 18:07:40
-- 信物之魂背包cell
local HeroBadgeGemBagCell = class('HeroBadgeGemBagCell', cc.Node)
function HeroBadgeGemBagCell:create()
    local cell = HeroBadgeGemBagCell.new()
	CCBLoadFile('HeroBadgeGemBagCell', cell)
    cell:initView()
    return cell
end

function HeroBadgeGemBagCell:initView()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_btnItem:setSwallowsTouches(false)
end

function HeroBadgeGemBagCell:refreshCell(info, idx)
    -- 刷新
end

function HeroBadgeGemBagCell:setIdx( idx )
	-- body
end

function HeroBadgeGemBagCell:onEnter()
    -- body
end

function HeroBadgeGemBagCell:onExit()
    -- body
end

return HeroBadgeGemBagCell