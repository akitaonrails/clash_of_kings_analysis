-- @Author: yanwei
-- @Date:   2019-11-26 15:49:23
-- @Last Modified by:   yanwei
-- @Last Modified time: 2019-12-06 20:50:45
local DarkCivilizationCtr = require('game.darkCivilization.DarkCivilizationCtr')
local DarkCivExplain = class('DarkCivExplain', cc.Node)

function DarkCivExplain:create( ... )
	local node = DarkCivExplain.new()
	Drequire("game.darkCivilization.DarkCivExplain_ui"):create(node, 0)
	if node:initUI() then
		return node
	end
end

function DarkCivExplain:initUI()
    self:setAnchorPoint(ccp(0.5, 0.5))
	local viewSize = self.ui.m_nodeContain:getContentSize();
	self.scrollView = CCScrollView:create(viewSize)
    self.scrollView:setDirection(kCCScrollViewDirectionVertical)
    self.scrollView:setPosition(cc.size(viewSize.width/2, viewSize.height/2))
    self.ui.m_nodeContain:addChild(self.scrollView)
    local contentLabel = cc.Label:create()
    contentLabel:setAnchorPoint(cc.p(0, 0))
    contentLabel:setSystemFontSize(20)
    contentLabel:setColor(cc.c3b(255, 255, 255))
    contentLabel:setString('params.text')
    contentLabel:setDimensions(viewSize.width, 0)
    self.scrollView:addChild(contentLabel)
    --内容走配置
    local des = DarkCivilizationCtr.getInstance():getCityProByIndex('k5')
    contentLabel:setString(getLang(des))

    local contentSize = cc.size(viewSize.width, contentLabel:getContentSize().height)
    self.scrollView:setContentSize(contentSize);
    self.scrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height));
	return true
end

function DarkCivExplain:updateUI(  )
	
end

return DarkCivExplain

