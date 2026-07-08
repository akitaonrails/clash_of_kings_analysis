-- 巨龙S11冠军组分组单元
local DragonBattleS11ChampionGroupNode = class("DragonBattleS11ChampionGroupNode", cc.Layer)

function DragonBattleS11ChampionGroupNode:create(param)
    local node = DragonBattleS11ChampionGroupNode.new()
    Drequire("game.dragonBattle.S11.DragonBattleS11ChampionGroupNode_ui"):create(node, 0)
    node:initNode(param)
    return node
end

function DragonBattleS11ChampionGroupNode:initNode(param)
    self.cnodeType = param
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()

    self.m_data = {}
    for index = 1, 2 do
        self.ui["m_node"..index]:setVisible(index==self.cnodeType)
    end

    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
    return true
end

function DragonBattleS11ChampionGroupNode:refreshView(group, data, canAdd, params)
    if table.isNilOrEmpty(data) then return end
    table.sort(data, function (a, b)
		if table.isNilOrEmpty(a.alliance) then
			return false
		elseif table.isNilOrEmpty(b.alliance) then
			return true
		else
			return atoi(a.alliance.dragonBattleRank) < atoi(b.alliance.dragonBattleRank)
		end
	end )

    self.m_data = data
    self.group = group
	self.canAdd = canAdd
	self.params = params
	self.nextRank = atoi(params.nextRank)
	self.nextTime = tonumber(params.nextTime) or 0
	self.selfRank = atoi(params.selfRank)
	self.selfTime = tonumber(params.selfTime) or 0
	local playerInfo = GlobalData:call("getPlayerInfo")
    local selfAllianceId = playerInfo:call("getAllianceId")
	local haveSelf = false
	for index = 1, #data do
        local cData = data[index]
		if cData and not table.isNilOrEmpty(cData.alliance) then
			local allianceInfo = cData.alliance
			if allianceInfo.allianceId == selfAllianceId then 
				haveSelf = true
				break
			end
		end
    end

	local bgSpr = haveSelf and "DBS11_group_bg_05.png" or "DBS11_group_bg_01.png"
	self.ui["m_bg"..self.cnodeType]:setSpriteFrame(utils.getSafeSpriteFrame(bgSpr, "DBS11_group_bg_01.png"))
	local bgSize = self.cnodeType == 1 and cc.size(338,317) or  cc.size(338,267)
	self.ui["m_bg"..self.cnodeType]:setContentSize(bgSize)
	for index = 1, 2 do
		local pSprName = string.format("m_pSpr%d_%d", self.cnodeType, index)
		local pSpr = haveSelf and "DBS11_group_bg_06.png" or "DBS11_group_bg_02.png"
		self.ui[pSprName]:setSpriteFrame(utils.getSafeSpriteFrame(pSpr, "DBS11_group_bg_02.png"))
	end
	local groupLabel = self.ui["m_groupLabel"..self.cnodeType]
	local addLabel = self.ui["m_addLabel"..self.cnodeType]
    groupLabel:setString(getLang("52045322", self.dbs8Ctrl:getGroupStrByIndex(group)))
    local addDesc = canAdd and getLang("52525556") or getLang("52525566")
    addLabel:setString(addDesc)
	local groupColor = haveSelf and cc.c3b(231, 215, 193) or cc.c3b(193, 226, 231)
	local addColor = haveSelf and cc.c3b(187, 161, 131) or cc.c3b(136, 170, 176)
	groupLabel:setColor(groupColor)
	addLabel:setColor(addColor)	
	local timeLabel = self.ui["m_timeLabel"..self.cnodeType]
	-- timeLabel:setString(self.dbs8Ctrl:getMatchTimeStr(group))
	-- local timeColor = haveSelf and cc.c3b(148, 133, 116) or cc.c3b(111, 131, 137)
	-- timeLabel:setColor(timeColor)
	timeLabel:setVisible(false)

    local viewName = "m_listTableView"..self.cnodeType
    self.ui:setTableViewDataSource(viewName, self.m_data)
end

function DragonBattleS11ChampionGroupNode:onTouchBegan(x, y)
	local touchAreaA = self.ui["m_pSpr"..self.cnodeType.."_1"]
	local touchAreaB = self.ui["m_pSpr"..self.cnodeType.."_2"]
	if isTouchInside(touchAreaA, x, y) or isTouchInside(touchAreaB, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleS11ChampionGroupNode:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end

	local touchAreaA = self.ui["m_pSpr"..self.cnodeType.."_1"]
	local touchAreaB = self.ui["m_pSpr"..self.cnodeType.."_2"]
	if isTouchInside(touchAreaA, x, y) or isTouchInside(touchAreaB, x, y) then
		if self.canAdd then -- 加入该组
			if not self.dbs8Ctrl:operationAuthority() then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200383"))
				return 
			end

			local canJoinGroup = (self.nextTime == 0) or self.nextTime > self.selfTime
			if not canJoinGroup then
				if self.nextRank > 0 and self.selfRank > 0 then
					local now = WorldController:call("getInstance"):call("getTime")
					local timeLeftNext = self.nextTime - now > 0 and self.nextTime - now or 0
					local timeLeftSelf = self.selfTime - now > 0 and self.selfTime - now or 0
					local str =  getLang("52525668", self.nextRank, CC_SECTOA(timeLeftNext/1000), self.selfRank, CC_SECTOA(timeLeftSelf/1000))
					YesNoDialogExp(nil, str, nil, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
				end
				return
			end
			
			local function confirmFunc ()
				utils.requestServer( 'dragonBattle8.chooseGroup', {{"group",CCInteger:create(self.group)}}, nil, function ( tbl )
					-- utils.dump( tbl, 'dragonBattle8.chooseGroup,,,')
					postNotification("MsgDragonBattleS8ChooseGroup")
					self.dbs11Ctrl:reqGetDragonBattleInfo()
				end )   
			end
			local str = getLang('52525558', self.dbs8Ctrl:getGroupStrByIndex(self.group), self.dbs8Ctrl:getMatchTimeStr(self.group))
			YesNoDialogExp(nil, str, confirmFunc, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
		else -- 查看详情
			local view = Drequire("game.dragonBattle.S11.DragonBattleS11ChampionGroupView"):create(self.group, self.m_data)
			PopupViewController:addPopupView(view)
		end
	end
end

return DragonBattleS11ChampionGroupNode