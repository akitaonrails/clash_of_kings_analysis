-- 部队救援
local TreatmentView = class('TreatmentView', PopupBaseView)
local TreatmentArmyCell = class('TreatmentArmyCell', CCTableViewCell)

function TreatmentView:ctor()
	Drequire("game.Treatment.TreatmentView_ui"):create(self,0)
	self.ctrl = require("game.Treatment.TreatmentCtl").getInstance()
end

function TreatmentView:create(param)
	CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Treatment_face")
    local view = TreatmentView.new()
	if view:initView(param) then 
    	return view 
    end
end

function TreatmentView:initView(param)
	self.param = param
	self.m_viewTreatmentType = param.viewTreatmentType
	self.deadArmyMap = {}
	self.showReviveUpAni = false
	self.ctrl:setPotionNum(param.potionNum)
	self:initTableView()
	self:updateView(param)
	return true
end

function TreatmentView:updateView(param)
	param.viewTreatmentType = self.m_viewTreatmentType
	self.param = param
	local deadArmyMap = param.deadArmyMap or {}
	self.deadArmyMap = self:getShowData(deadArmyMap)
	self.showReviveUpAni = false
	self.ui.m_bannerSpr1:setVisible(self.m_viewTreatmentType == 1)
	self.ui.m_bannerSpr2:setVisible(self.m_viewTreatmentType == 2)

	local curRecoveredPer = atoi(param.curRecover)*0.01
	local recoverMax = atoi(param.recoverMax)*0.01
	local useRecover = atoi(param.useRecover)*0.01
	self:addRichLabel(self.ui.m_lbRevivedNode,1,getLang("52661610"),useRecover,recoverMax)
	local injuredTotalNum = param.total or 0
	self:addRichLabel(self.ui.m_lbTotalNode,2,getLang("52661609"),CC_CMDITOA(injuredTotalNum))

	if self.m_viewTreatmentType == 2 then
		self.canBaseRevive = atoi(param.curRecover)>0
		self:addRichLabel(self.ui.m_lbSupportNode,3,getLang("52793459"),curRecoveredPer,nil,"12c326ff")
		local x, y = self.ui.m_lbRefNode:getPosition()
		self.ui.m_lbTotalNode:setPosition(ccp(x,y))
		self.ui.m_lbSupportNode:setPosition(ccp(x,y + 35*1))
		self.ui.m_lbBaseReviveNode:setVisible(false)
		self.ui.m_lbRevivedNode:setPosition(ccp(x,y + 35*2))
	else
		local curBaseRevived = atoi(param.curRecover)*0.01
		local baseRecover = atoi(param.baseRecover)*0.01
		local maxSupportRevivePer = recoverMax - baseRecover
		local curSupportRevivePer = curBaseRevived - baseRecover
		self.canBaseRevive = atoi(param.useRecover) < atoi(param.curRecover)
		self.ui.m_lbBaseReviveNode:setVisible(true)
		self:addRichLabel(self.ui.m_lbBaseReviveNode,3,getLang("52661611"),baseRecover)
		self:addRichLabel(self.ui.m_lbSupportNode,1,getLang("52661612"),curSupportRevivePer,maxSupportRevivePer)
	end
	self.ui.m_lbNoData:setVisible(#self.deadArmyMap <= 0)
	local noDataDesc = param.noDataDesc or getLang("52661615")
	self.ui.m_lbNoData:setString(noDataDesc)
	self.m_tableView:reloadData()

	local reviveEnabled = false
	local supportEnabled = false
	local canRevive =  #self.deadArmyMap > 0 and self.canBaseRevive
	if self.m_viewTreatmentType == 1 then
		local ctrl = require("game.NewWorld.FactionController").getInstance()
		local curFactionState = ctrl:getFactionState()
		reviveEnabled = curFactionState == FACTION_STATE.AWARD_STATE and canRevive
		supportEnabled = curFactionState == FACTION_STATE.AWARD_STATE
	elseif self.m_viewTreatmentType == 2 then
		reviveEnabled = canRevive
		supportEnabled = true
	end
	self.ui.m_reviveBtn:setEnabled(reviveEnabled)
	self.ui.m_supportBtn:setEnabled(supportEnabled)
	self:updatePotionNum()
end

function TreatmentView:addRichLabel(pNode,txtType,title,num1,num2,colorStr)
	pNode:removeAllChildren()
	local tempStr = ""
	local str = ""
	if txtType == 1 then
		tempStr = title..string.format("%s%%/%s%%",num1,num2)
		str = string.format("<s 18><c bcbcbcff>%s<c 12c326ff>",title)..num1.."%".."<c c7b58bff>".."/"..num2.."%"
	elseif txtType == 2 then
		tempStr = title..num1
		str = string.format("<s 18><c bcbcbcff>%s<c c7b58bff>",title)..num1
	elseif txtType == 3 then
		colorStr = colorStr or "c7b58bff"
		tempStr = title..string.format("%s%%",num1)
		str = string.format("<s 18><c bcbcbcff>%s<c %s>",title,colorStr)..num1.."%"
	end
	local tempLb = cc.Label:createWithSystemFont(tempStr, "Helvetica", 18)
    local width = tempLb:getContentSize().width+5
	local richLabel = IFHyperlinkText:call("create", str, cc.size(width,40))
	if self.m_viewTreatmentType == 2 then
		richLabel:setAnchorPoint(cc.p(1,0.5))
	end
	pNode:addChild(richLabel)
end

function TreatmentView:updatePotionNum()
	local count = self.ctrl:getPotionNum()
	local desc = getLang("52661616")
	local iconStr = self.ctrl:getCostItemPic(self.m_viewTreatmentType)
	self.ctrl:addAndUpdOwnNode({baseNode=self.ui.m_numNode,icon = iconStr,iconMaxSize=45,descFontSize=18,desc=desc,count=count})
end

function TreatmentView:initTableView()
	self.ui.m_pNodeTableView:removeAllChildren()
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	local size = self.ui.m_pItemTableView:getContentSize()
    local m_pItemTableViewY = self.ui.m_pItemTableView:getPositionY()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(cc.size(size.width,size.height))
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setPosition(cc.p(-size.width/2,-size.height))
    self.ui.m_pNodeTableView:addChild(self.m_tableView)
end

function TreatmentView:gridAtIndex(tab, idx)
    local index = idx+1
	if index > #self.deadArmyMap then
		return 
	end
	local cell = tab:dequeueGrid()
    local itemdata = self.deadArmyMap[index]
    if not cell then 
        cell = TreatmentArmyCell:create(itemdata, index) 
    else 
        cell:refreshCell(itemdata, index)
    end	
	return cell
end

function TreatmentView:numberOfCellsInTableView()
   return  #self.deadArmyMap
end

function TreatmentView:numberOfGridsInCell()
    return 1
end

function TreatmentView:gridSizeForTable()
    return 640, 125
end

function TreatmentView:getShowData(arr)
    local temp = {}
	local showMaxCount = 2
    local groupIndex = 0
    local index = 0
    for _, v in pairs(arr) do
        local i = math.floor(index/showMaxCount)
        if i ~= groupIndex then 
            groupIndex = i
        end
        if temp[groupIndex+1] == nil then 
            temp[groupIndex+1] = {}
        end
		v.showAni = self.showReviveUpAni
        table.insert(temp[groupIndex+1], v)
        index = index+1
    end
    return temp
end

-- 立即复活
function TreatmentView:onClickRevive()
	if not self.canBaseRevive then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52661625"))
		return
	end
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local cmdname = 'clashCivilizationPotion.cureDirect'
	if self.m_viewTreatmentType == 2 then
		cmdname = "throneFight2026.cureDirect"
	end
	utils.requestServer(cmdname, nil, nil, function ( tbl )
        dump(tbl, "TreatmentCtl:reqAidReviveBase")
		self:revertArmy(tbl.recoverMap)
		self.showReviveUpAni = true
        self.ctrl:reqTreatmentInfo(self.m_viewTreatmentType)
	end)
end

function TreatmentView:revertArmy(recoverMap)
	dump(recoverMap, " revertArmy recoverMap")
	local recoverNum = 0
    local _armylist = GlobalData:call("shared"):getProperty("armyList") 
    for _, v in pairs(recoverMap or {}) do
		local armyId = v.armyId
        local armyInfo = _armylist[armyId]
        if armyInfo then
            local free = armyInfo:getProperty("free")
            local march = armyInfo:getProperty("march")
            free = free + tonumber(v.num)
            free = free > 0 and free or 0
			recoverNum = recoverNum + tonumber(v.num)
            armyInfo:setProperty("free", free)
        end
    end
	if recoverNum > 0 then
		FlyHint:call("createNoWait", "", "", getLang("52661633", recoverNum), 3, 0)
	end
end

function TreatmentView:onUpdateView(dict)
	local data = dictToLuaTable(dict)
	dump(data,"onUpdateView---")
	self:updateView(data)
end

function TreatmentView:onClickSupport()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.Treatment.TreatmentAidRankView"):create(self.param)
    PopupViewController:addPopupInView(view)
end

function TreatmentView:onEnter()
	self:setTitleName(getLang("52661607"))
	self:updateTimer()
	self:updatePotionNum()
	registerScriptObserver(self, self.onUpdateView, "TreatmentView_update")
end

function TreatmentView:onExit()
	if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
	unregisterScriptObserver(self, "TreatmentView_update")
end

function TreatmentView:updateTimer()
	local endTime = -1
	local str = getLang("52661630")
	if self.m_viewTreatmentType == 1 then
		local ctrl = require("game.NewWorld.FactionController").getInstance()
		local curFactionState = ctrl:getFactionState()
		if not (curFactionState == FACTION_STATE.FIGHTING_STATE or curFactionState == FACTION_STATE.AWARD_STATE) then
			return
		end
		local info = ctrl:getFactionKingdomInfoData()
		endTime = tonumber(info.endTime or 0) / 1000
		str = curFactionState == FACTION_STATE.AWARD_STATE and getLang("52661630") or getLang("52661624")
	elseif self.m_viewTreatmentType == 2 then
		local ctrl = require("game.WelfareIntegrate.FightForThrone.FightForThroneController").getInstance()
    	endTime = atoi(ctrl.m_currentRoundEndTime)/1000
	end

	if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
	self.timerId = XEvtTimer:createCounterTimer(endTime, function(last)
		if not tolua.isnull(self) then
			self.ui.m_timeNode:removeAllChildren()
			if last < 0 then
				if self.timerId then
					XEvtTimer:cancelTimer(self.timerId)
					self.timerId = nil
				end
			else
				local txt = string.join('', '<s 19><c bcbcbcFF>', str, '<s 19><c c8b58bFF>', CC_SECTOA(last))
				local contentLabel = IFHyperlinkText:call("create",txt,cc.size(600,0), true, false)
				contentLabel:setAnchorPoint(ccp(0.5, 0.5))
				self.ui.m_timeNode:addChild(contentLabel)
			end
		end
	end)
end

----------------- TreatmentArmyCell start-----------------------
function TreatmentArmyCell:create(info, idx)
    local cell = TreatmentArmyCell.new()
    CCBLoadFile('TreatmentArmyCell', cell)
    cell:initCell(info, idx)
    return cell
end

function TreatmentArmyCell:initCell(info, idx)
	self:refreshCell(info, idx)
end

function TreatmentArmyCell:refreshCell(info, idx)
    self.m_infoList = info
	self.m_idx = idx
	for index = 1, 2 do
		local oneInfo = info[index]
		local showState = not table.isNilOrEmpty(oneInfo)
		self["m_node"..index]:setVisible(showState)
		if showState then
			self.m_soldierId = oneInfo.armyId
			self:addDescNode(self["m_numNode"..index], {count = CC_CMDITOA(oneInfo.dead), desc = getLang("52661617")})
			self:addDescNode(self["m_recoverNode"..index], {count = CC_CMDITOA(oneInfo.useRecoverDead), desc = getLang("52661618"), showAni = oneInfo.showAni==true})
			self["m_iconNode"..index]:removeAllChildren()
			local picName = ArmyController:call("getInstance"):call("getArmyIconById", self.m_soldierId)
			local star = ArmyController:call("getInstance"):call("getStarlvById", self.m_soldierId)
			local pic = SoldierIconCell:call("create", picName, 100, self.m_soldierId, true, star)
			self["m_iconNode"..index]:addChild(pic)
			pic:setPositionY(-10)
			self["m_levelNode"..index]:removeAllChildren()
			local num1 = CCCommonUtilsForLua:getPropByIdGroup("arms", self.m_soldierId, "level")
			local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))
			self["m_levelNode"..index]:addChild(pic1)
		end
	end
end

function TreatmentArmyCell:addDescNode(baseNode,data)
	if not baseNode then return end
	baseNode:removeAllChildren()

	local str = data.desc .. data.count
	local tempLabel = cc.Label:createWithSystemFont(str, "Helvetica", 18, cc.size(0.0,0))
	local tempTitleLabel = cc.Label:createWithSystemFont(data.desc, "Helvetica", 18, cc.size(0.0,0))
	local sizeWT= tempTitleLabel:getContentSize().width
	local sizeW = tempLabel:getContentSize().width
	local hyperText = "<s 18><c 898989ff>" .. data.desc .."<c b69e77ff>".. data.count
	local descLabel = IFHyperlinkText:call("create", hyperText, cc.size(sizeW+10,0), true)
	descLabel:setAnchorPoint(cc.p(0, 0.5))
	baseNode:addChild(descLabel)
	if data.showAni then
		CCLoadSprite:call("loadDynamicResourceByName", "UpLevelEffect_face")
		local posX = sizeWT + (sizeW-sizeWT)*0.5
		self:playAniByName(baseNode, "upLevelEffect2", "sk_upLevelEffect2", "animation", false, posX)
	end

	return baseNode
end

function TreatmentArmyCell:playAniByName(pNode, jsonName, atlasName, aniName, loopState, posX)
    local atlasfile    = atlasName..".atlas"
    local jsonfile     = jsonName..".json"
    local animationObj = utils.createSpineAnimation(atlasfile, jsonfile)
    if animationObj then
		animationObj:setPositionX(posX)
        pNode:addChild(animationObj)
		if not loopState then
			local function spineEventComplete(event)
				animationObj:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
				animationObj:removeFromParent()
			end
			animationObj:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
		end
        animationObj:setAnimation(0, aniName, loopState)
    end
end
----------------- TreatmentArmyCell end-----------------------

return TreatmentView