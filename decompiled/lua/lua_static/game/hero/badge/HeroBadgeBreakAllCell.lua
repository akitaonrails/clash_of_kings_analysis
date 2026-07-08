-- @Author: yanwei
-- @Date: 2021-04-02 11:58:56
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-04-02 12:01:50
-- 全部分解cell
local BadgeBase = Drequire('game.hero.badge.HeroBadgeItemBase')
local HeroBadgeBreakAllCell = class('HeroBadgeBreakAllCell', cc.Node)

function HeroBadgeBreakAllCell:create( state,quality,num,callback )
	local node = HeroBadgeBreakAllCell.new()
	node:setAnchorPoint(ccp(0.5, 1))
	CCBLoadFile('HeroBadgeBreakAllCell', node)
	node:initView(state,quality,num,callback)
	return node
end

function HeroBadgeBreakAllCell:initView(state,quality,num,callback)
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.m_state = state --是否选中
    self.m_quality = tonumber(quality) --品质
    self.m_num = num--数量
    self.m_callback = callback
    self:createRichContent()
    self:freshState()
end

function HeroBadgeBreakAllCell:createRichContent(  )
	-- 富文本
	self.m_lbl:setString('')
	local color = BadgeBase:getFFColor(self.m_quality)
	local colorDialog = getLang(BadgeBase:getColorDialog(self.m_quality))
	local content = table.concat({'<s 22><c 7E8A90FF>',getLang('9711902'), '<c', color, '>', colorDialog, '<c 7E8A90FF>',getLang('671752',self.m_num)}, '')
	richText = IFHyperlinkText:call("create", content, cc.size(400,0), true)
	richText:setAnchorPoint(ccp(0, 0.5))
	self.m_lbl:getParent():addChild(richText)
	richText:setPosition(self.m_lbl:getPosition())
end

function HeroBadgeBreakAllCell:freshState( ... )
	-- 刷新状态
	self.m_sprCheck:setVisible(self.m_state)
end

function HeroBadgeBreakAllCell:onClickCheck( ... )
	-- 选中
	self.m_state = not self.m_state
	self:freshState()
	if self.m_callback then
		self.m_callback(self.m_quality, self.m_state)
	end
end

function HeroBadgeBreakAllCell:onEnter( ... )
	-- body
end

function HeroBadgeBreakAllCell:onExit( ... )
	-- body
end

return HeroBadgeBreakAllCell