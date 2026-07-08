local CivilizationCelebrationBuffNode = class("CivilizationCelebrationBuffNode",
	function() 
		return cc.Layer:create()
	end
)

function CivilizationCelebrationBuffNode:create(params)
	local view = CivilizationCelebrationBuffNode.new()
	Drequire("game.civilization.Carnival.CivilizationCelebrationBuffNode_ui"):create(view, 0)
	if view:initView(params) then
		return view
	end
end

function CivilizationCelebrationBuffNode:initView(params)
	self.ccCtrl = require("game.civilization.Carnival.CivilizationCarnivalController").getInstance()
	self.m_params = params
	self:setView()
	return true
end

function CivilizationCelebrationBuffNode:onEnter()
	
end

function CivilizationCelebrationBuffNode:onExit()
end

function CivilizationCelebrationBuffNode:setView()
	local orginBuff,sourceData = self.ccCtrl:getBuffInfo()
	if self.m_params.activiies then
		if not self.ccCtrl:isBuffActive() then
			self.m_params.activiies = "" -- 重置激活的buff
		end
		local actArr = {}
		if self.m_params.activiies ~= "" then
			actArr = string.split(self.m_params.activiies, ";")
		end
		for i=1, #sourceData do 
			sourceData[i].canBuy = 0
			if i == #actArr + 1 then
				sourceData[i].canBuy = 1
			end 
			for j=1, #actArr do
				if actArr[j] == sourceData[i].pId then
					sourceData[i].act = 1
				end
			end
		end
	end

	local resultData = {}
	for i=1, #sourceData do
		if sourceData[i].pId and sourceData[i].pId ~= "" then
			table.insert(resultData, #resultData+1, sourceData[i])
		end
	end
	
	self.ui:setTableViewDataSource("m_listTableView", resultData)

	local tempY = -10
	local addY = -30
	local lblLen = 620
	for i=1, #orginBuff do
		local str = getLang(orginBuff[i])
		local label = cc.Label:createWithSystemFont(str, "Helvetica", 22, cc.size(lblLen,0))
		local color = cc.c3b(93, 207, 0)
		if self.ccCtrl.ccActStatus ~= self.ccCtrl.ccActStatusEnum.open then
			color = cc.c3b(125, 125, 125)
			label:setSystemFontSize(18)
			label:setString(str .. getLang("623062"))
		else
			-- 创建一个同样的label，加粗字体用
			local labeltemp = cc.Label:createWithSystemFont(str, "Helvetica", 22, cc.size(lblLen,0))
			labeltemp:setColor(color)
			self.ui.m_layerBuffArr:addChild(labeltemp)
			labeltemp:setPosition(320, tempY)
		end

		label:setColor(color)
		self.ui.m_layerBuffArr:addChild(label)
		label:setPosition(320, tempY)
		tempY = tempY + addY
	end

	for i=1, #sourceData do
		for j=1, #sourceData[i].buff do
			local str = getLang(sourceData[i].buff[j])
			local label = cc.Label:createWithSystemFont(str, "Helvetica", 22, cc.size(lblLen,0))
			local color = cc.c3b(93, 207, 0)
			if sourceData[i].act == 0 or self.ccCtrl.ccActStatus ~= self.ccCtrl.ccActStatusEnum.open then
				color = cc.c3b(125, 125, 125)
				label:setSystemFontSize(18)
			else
				-- 创建一个同样的label，加粗字体用
				local labeltemp = cc.Label:createWithSystemFont(str, "Helvetica", 22, cc.size(lblLen,0))
				labeltemp:setColor(color)
				self.ui.m_layerBuffArr:addChild(labeltemp)
				labeltemp:setPosition(320, tempY)
				label:setString(str .. getLang("623063"))
				labeltemp:setString(str .. getLang("623063"))
			end
			label:setColor(color)
			self.ui.m_layerBuffArr:addChild(label)
			label:setPosition(320, tempY)
			tempY = tempY + addY
		end
	end
end

function CivilizationCelebrationBuffNode:onClickGo()
	CCCommonUtilsForLua.jumpToTarget(7, "35")
end

return CivilizationCelebrationBuffNode