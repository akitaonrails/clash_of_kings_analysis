local DragonBattleS11DrawCell = class("DragonBattleS11DrawCell",
	function()
		return cc.Layer:create()
	end
)

function DragonBattleS11DrawCell:create(idx)
	local cell = DragonBattleS11DrawCell.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11DrawCell_ui"):create(cell)
	cell:initView()
	return cell
end

function DragonBattleS11DrawCell:initView()
	self.nodePosArr = {}
	for index = 1, 4 do
		local cnode = self.ui["m_pNode"..index]
		self.nodePosArr[index] = {x=cnode:getPositionX(), y=cnode:getPositionY()}
		cnode:setVisible(false)
	end
	local selfAllianceId = ""
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if playerInfo and playerInfo:call("isInAlliance") then
        selfAllianceId = playerInfo:call("getAllianceId")
    end
	self.selfAllianceId = selfAllianceId

    return true
end

function DragonBattleS11DrawCell:refreshCell(data, rowIdx)
	self.data = data
	self.rowIdx = rowIdx
	for index = 1, 4 do
		local cData = self.data[index]
		if table.isNilOrEmpty(cData) then
			return
		end
		local cnode = self.ui["m_pNode"..index]
		cnode:setVisible(true)
		self:updSign(index, cData)
		local aTime = 1.2
		local rotateNum = math.random(-5, 5)
		local x = math.random(-10, 10)
		local y = math.random(0, 10)
		local moveBy1 = cc.MoveBy:create(aTime, ccp(x, -y))
		local moveBy2 = cc.MoveBy:create(aTime, ccp(-x, y))
		local rotateNum2 = math.random(-8, 8)
		local spawn1 = cc.Spawn:create(moveBy1, cc.RotateTo:create(aTime,-rotateNum))
		local spawn2 = cc.Spawn:create(moveBy2, cc.RotateTo:create(aTime,rotateNum2))
		local seq = cc.Sequence:create(spawn1,spawn2)
		local action = cc.RepeatForever:create(seq)
		cnode:setRotation(rotateNum)
		cnode:runAction(action)
	end
end

function DragonBattleS11DrawCell:onClickChooseBtn(pSender, event)
	local tag = pSender:getTag()
	local cData = self.data[tag]
	local signNum = atoi(cData.sign)
	if signNum>0 then return end
	if self.myDelegate then
		-- local idx = (self.rowIdx - 1) * 4 + tag
		self.myDelegate:onClickChoose(self, tag, self.rowIdx)
	end
end

function DragonBattleS11DrawCell:updSign(idx, cData, signStr)
	if table.isNilOrEmpty(cData) then return end
	if signStr and self.selfAllianceId==cData.allianceId then
		cData.sign = signStr
		self.ui["m_selectNode"..idx]:setVisible(false)
	end
	local signNum = atoi(cData.sign)
	self.ui["m_drawBg"..idx]:setVisible(signNum<=0)
	self.ui["m_open"..idx]:setVisible(signNum>0)
	if signNum>0 then
		self.ui["m_drawNum"..idx]:setString(cData.sign)
		local abbr = cData.abbr or ""
		local serverId = cData.serverId or ""
		self.ui["m_abbr"..idx]:setString(string.format( "#%s %s",serverId, abbr))
		local showSelectSpr = self.selfAllianceId==cData.allianceId
		self.ui["m_selectSpr"..idx]:setVisible(showSelectSpr)
	end
end

function DragonBattleS11DrawCell:updChoose(idx, rowIdx)
	for index = 1, 4 do
		local isSelect = self.rowIdx == rowIdx and idx == index
		local selectSprNode = self.ui["m_selectNode"..index]
		selectSprNode:setVisible(isSelect)
		if isSelect then
			selectSprNode:stopAllActions()
			selectSprNode:setOpacity(0)
			local fade_in = cc.FadeIn:create(0.2)
			selectSprNode:runAction(fade_in)
		end
	end
end

function DragonBattleS11DrawCell:getCardPosByIdx(idx)
	return self.nodePosArr[idx]
end

return DragonBattleS11DrawCell