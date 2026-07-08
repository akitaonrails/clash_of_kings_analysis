local LongPressTipNode = class("LongPressTipNode",cc.Node)
function LongPressTipNode:create(params)
	local node = LongPressTipNode.new()
	if params.ccbi then
		utils.getExtendClass( "Template_ui" ):create(node,params.ccbi,0,nil,true)
	else
		utils.getExtendClass( "Template_ui" ):create(node,"LongPressTipNode.ccbi",0,nil,true)
	end
	if node:initNode(params) then
        return node
    end
end

function LongPressTipNode:initNode(params)
	self.m_params = params
	if not params or string.isNilOrEmpty(params.content) then
		return false
	end
	if params.moduleType then -- cd
		CResponseManager:getInstance():startCalCD(params.moduleType)
	end

	local text = getLang(params.content)
	self.ui.m_lbTip:setString(text)

	local viewSize = self.ui.m_lbTip:getContentSize()
	local desLabel = cc.Label:createWithSystemFont(text, "Helvetica", 18, cc.size(viewSize.width,0))
	local isOverlen = desLabel:getContentSize().height > viewSize.height
	if isOverlen then
		self:createDescMar(text)
	end
	self.ui.m_lbTip:setVisible(not isOverlen)
	self.ui.m_lbTipMar:setVisible(isOverlen)

	return true
end

function LongPressTipNode:createDescMar(text)
	if self.m_descMar then
		return
	end
	local viewSize = self.ui.m_lbTip:getContentSize()
	local descMar = self.ui.m_lbTipMar:getChildByTag(1)
	if not descMar then
		descMar = cc.Marquee:createFull("", {x=0, y=0, width=viewSize.width, height=viewSize.height}, 18, 10, cc.MARQUEE_STYLE_UP, cc.c3b(82,79,79), cc.VERTICAL_TEXT_ALIGNMENT_TOP, "Helvetica")
		descMar:setTag(1)
		self.ui.m_lbTipMar:addChild(descMar)
		self.m_descMar = descMar
	end
	descMar:setString(text)
end

function LongPressTipNode:onEnter()
	if self.m_params and self.m_params.contentShowTime then
		self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) 
			if not tolua.isnull(self) then
				self:removeFromParent()
			end
		end, self.m_params.contentShowTime, false)
	end
end

function LongPressTipNode:onExit()
	if self.m_entryId then
	    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	    self.m_entryId = nil
	end
end

function LongPressTipNode:setContent(text)
	local viewSize = self.ui.m_lbTip:getContentSize()
	local desLabel = cc.Label:createWithSystemFont(text, "Helvetica", 18, cc.size(viewSize.width,0))
	local isOverlen = desLabel:getContentSize().height > viewSize.height
	self.ui.m_lbTip:setVisible(not isOverlen)
	self.ui.m_lbTipMar:setVisible(isOverlen)
	self.ui.m_lbTip:setString(text)
	if not self.m_descMar then
		self:createDescMar(text)
	else
		self.m_descMar:setString(text)
	end
end

return LongPressTipNode