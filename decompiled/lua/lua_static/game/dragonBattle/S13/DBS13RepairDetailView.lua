-- s13建筑修复
local DBS13RepairDetailView = class("DBS13RepairDetailView", PopupBaseView)
local DBS13RepairDetailCell = class('DBS13RepairDetailCell', CCTableViewCell)
local DBS13RepairYuanJunCell = class('DBS13RepairYuanJunCell', CCTableViewCell)
local YuanJunInfoLua = Drequire("game.NewWorld.YuanJunInfoLua")

function DBS13RepairDetailView:create(params)
	local view = DBS13RepairDetailView.new()
	Drequire("game.dragonBattle.S13.DBS13RepairDetailView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DBS13RepairDetailView:initView(params)
	CCLoadSprite:call("loadDynamicResourceByName", "dragon_building")
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.dbs13Ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
 	
	self.m_cityIndex = params.index
	self.m_cityType = params.cityType
    local cityInfo = WorldController:call("getCityInfoByIndex", params.index)
    self.m_cityInfo = cityInfo
	self.tileServerId = cityInfo:getProperty("tileServerId")
	local onceTime, onceSoldiers, onceRepairNum = self.dbs13Ctrl:getConfigModel():getRepairingCfg()
	self.onceTime = onceTime
	self.onceSoldiers = onceSoldiers
	self.onceRepairNum = onceRepairNum
	self.m_data = {}
	self.m_openArr = {}
	self.leftRepairTime = 0
	self.showData = {}
	self.m_totalSoldiers = 0
	self.m_addTime = onceTime
	self.startTime = 0
	self:addTableView(self.ui.m_listNode)

	registerNodeEventHandler(self)
	return true
end

function DBS13RepairDetailView:refreshInfo()
	local detailData = self.m_data.dragonBattleBuildingDetail
	-- state 0未激活（破损） 1 修复中 2 激活（已修复/驻防）3 锁定
	local state = detailData.state
	local name,buildStateName = self.dbs13Ctrl:getConfigModel():getDBBuildNameAndState(atoi(self.m_cityType),state)
	local configModel = self.dbs13Ctrl:getConfigModel()
	local desc = configModel:getDBBuildDesc(atoi(self.m_cityType))
	local pic = "dragon_b"..self.m_cityType..".png"
	self.ui.m_lbName:setString(name)
	self.ui.m_lbNameState:setString(buildStateName)
	if CCLoadSprite:call("getSF", pic) then
        self.ui.m_buildSpr:setSpriteFrame(CCLoadSprite:call("getSF", pic))                         
    end
	CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_buildSpr, 120, true)
	self.ui.m_lbDesc:setString(desc)

	self.ui.m_lbRepairTimeTxt:setVisible(state == "1")
	self.ui.m_lbRepairTime:setVisible(state == "1")
	self.ui.m_lbRepairTimeTxt:setString(getLang("165044"))
	self.ui.m_lbRepairTime:setString("")
	local armyStateStr = getLang("115318","")
	self.leftRepairTime = 0
	if state == "1" then
		self.leftRepairTime = GlobalDataCtr.changeTime(atoi(detailData.fixEndTime)/1000)
		self.startTime = GlobalDataCtr.changeTime(atoi(detailData.fixStartTime)/1000)
	elseif state == "2" then
		armyStateStr = getLang("115320","")
	end
	self.ui.m_lbArmyDescTxt:setString(armyStateStr)
	self.ui.m_lbArmyDesc:setString(detailData.alreadySoldier.."/"..detailData.maxSoldier)
	
	local lbWidth = self.ui.m_lbBuildTxt:getContentSize().width
    local curPosXBuild = self.ui.m_lbBuildTxt:getPositionX() + lbWidth + 10
    self.ui.m_lbBuildNum:setPositionX(curPosXBuild)
    local curPosXArmy = self.ui.m_lbArmyDescTxt:getPositionX() + self.ui.m_lbArmyDescTxt:getContentSize().width + 10
    self.ui.m_lbArmyDesc:setPositionX(curPosXArmy)
	local lbWidth = self.ui.m_lbBuildTxt:getContentSize().width
    local curPosXRepair = self.ui.m_lbRepairTimeTxt:getPositionX() +  self.ui.m_lbRepairTimeTxt:getContentSize().width + 10
    self.ui.m_lbRepairTime:setPositionX(curPosXRepair)
	local lbWidth = self.ui.m_lbName:getContentSize().width
    local curPosXName = self.ui.m_lbName:getPositionX() +  self.ui.m_lbName:getContentSize().width + 10
    self.ui.m_lbNameState:setPositionX(curPosXName)

	self.m_buildName = name
	self.ui.m_titleTxt:setString(name)

	self:updCurDef()
	self:updateLeftTime()
end

function DBS13RepairDetailView:addTableView(parent)
	parent:setVisible(true)
	parent:removeAllChildren()
    local cellSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
    local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
	local tableCellTouched = function(tab, cell) self:tableCellTouched(tab, cell) end
    local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	
	local viewSize = parent:getContentSize()
    self.m_tabView = cc.TableView:create(viewSize)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:registerScriptHandler(tableCellTouched, cc.TABLECELL_TOUCHED)
    parent:addChild(self.m_tabView)
end

function DBS13RepairDetailView:cellSizeForTable(tab, idx)
	local index = idx + 1
	local cellData = self.showData[index]
    if not table.isNilOrEmpty(cellData) and cellData.m_open then
		local num = cellData.m_soldiers and #cellData.m_soldiers or 0
		local totalNum = num 
		if cellData.m_dragon then
			totalNum = totalNum + 1
		end
		if cellData.m_NewGenerals then
			totalNum = totalNum + 1
		end
	    local row = math.floor(totalNum/2)+ (totalNum%2==0 and 0 or 1)
		local addH = row * 100 + 20 + 140
		return 640, addH
    end
    return 640, 140
end

function DBS13RepairDetailView:numberOfCellsInTableView(tab)
    return #self.showData
end

function DBS13RepairDetailView:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = DBS13RepairDetailCell:create()
    end
	local cellData = self.showData[idx + 1]
	cellData.m_buildName = self.m_buildName
    cell:refreshCell(cellData, idx)
    return cell
end

function DBS13RepairDetailView:tableCellTouched(tab, cell)
	if cell.m_data.m_state == 0 then
		local arrivalTimeEnd = cell.m_data.m_arrivalTime
		if not arrivalTimeEnd then 
			self:openBattleView()
		end
	elseif cell.m_data.m_state == 1 or cell.m_data.m_state == 2 then
		local index = cell.m_idx + 1
		local cellData = self.showData[index]
		local openState = not cellData.m_open
		self.showData[index].m_open = openState
		self.m_openArr[index] = openState

		local mindy = self.m_tabView:minContainerOffset().y
		local cur = self.m_tabView:getContentOffset()
		self.m_tabView:reloadData()
		cur.y = cur.y + self.m_tabView:minContainerOffset().y - mindy
		self.m_tabView:setContentOffset(cur)
	end
end

function DBS13RepairDetailView:openBattleView()
	-- WorldController:call("openMarchDeploy", self.m_cityIndex, 0)
	local detailData = self.m_data.dragonBattleBuildingDetail
	if not detailData then return end
	local index = WorldController:call("getIndexByPoint", WorldController:call("getInstance"):getProperty("selfPoint"))
	local param = {
		startIndex = index,
		targetIndex = self.m_cityIndex,
		haveOwner = 0,
		maxForceNum = tonumber(detailData.maxSoldier),
	}
	local view = Drequire("game.CommonPopup.BattleView"):createViewForDBRepair(param)
    PopupViewController:addPopupInView(view)
end

function DBS13RepairDetailView:refreshView()
	self:refreshInfo()
	self.m_tabView:reloadData()
end

function DBS13RepairDetailView:updCurDef()
	local detailData = self.m_data.dragonBattleBuildingDetail
	local _maxFixValue = atoi(detailData.maxFixValue)
	local _curFixValue = atoi(detailData.fixValue)
	local curDef = _curFixValue
	if detailData.state == "1" then
		local totalTime = atoi(detailData.fixEndTime)/1000 - atoi(detailData.fixStartTime)/1000
		local timepass = getWorldTime() - self.startTime
		local count = math.floor(self.m_totalSoldiers / self.onceSoldiers)
		local defTemp = self.onceRepairNum * count
		local passTime = math.floor(timepass/self.onceTime)
		local passTemp = passTime * defTemp
		curDef = _curFixValue + passTemp
		curDef = math.floor(curDef)
	end
	if curDef > _maxFixValue then
		curDef = _maxFixValue
	end
	self.ui.m_lbBuildNum:setString(CC_ITOA(curDef).."/"..detailData.maxFixValue)
end

function DBS13RepairDetailView:updateLeftTime()
	if tolua.isnull(self) or self.ui == nil then return end
	if not self.leftRepairTime then return end
	local leftTime = self.leftRepairTime - getWorldTime()
	if leftTime >= 0 then
		local timepass = getWorldTime() - self.startTime
		local num2 =  math.floor(timepass) % self.onceTime
		self.m_addTime = num2 - 1
		if self.ui.m_lbRepairTime then self.ui.m_lbRepairTime:setString( CC_SECTOA(leftTime)) end
		if self.m_addTime <= 0 then
			self:updCurDef()
			self.m_addTime = self.onceTime
		end
	end
end

function DBS13RepairDetailView:onClickBtnBack()
	self:call("closeSelf")
end

function DBS13RepairDetailView:onTipBtnClick()
    LuaController:call("showFAQ","45344")
end

function DBS13RepairDetailView:onWorldDetail( dict )
	if dict == nil then
        return
    end
    dict = tolua.cast(dict, "CCDictionary")
    local data = dictToLuaTable(dict)
	self.m_data = data
	local dragonBattleBuildingDetail = data.dragonBattleBuildingDetail
	local showData = {}
	local army = dragonBattleBuildingDetail and dragonBattleBuildingDetail.army or {}
	local count = self.dbs13Ctrl:getConfigModel():getMaxDBRepairNum()
	for i=1,count do
		local yuan = YuanJunInfoLua.new()
		local data = army[i] or {}
		if not table.isNilOrEmpty(data) then
			data.state = dragonBattleBuildingDetail.state
			data.dragonBattleBuildingDetail = dragonBattleBuildingDetail
		end
        yuan:parseInfo(data)
        showData[#showData+1] = yuan
	end
	self.showData = showData

	--计算部队总数
    local function getTotalSoldiers(soldiers)
        local res = 0
        for k,v in pairs(soldiers or {}) do
            res = res + tonumber(v.count)
        end
        return res
    end
	local total = 0
	for key, value in pairs(army) do
		local count = getTotalSoldiers(value.soldiers)
		total = total + count
	end
	self.m_totalSoldiers = total

	self:refreshView()
end

function DBS13RepairDetailView:onRefreshView()
	self:reqDetail()
end

--点击详情   
function DBS13RepairDetailView:reqDetail()
	if not self.tileServerId or not self.m_cityIndex then
		return
	end
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.m_cityIndex, self.tileServerId)
    cmd:send()
end

function DBS13RepairDetailView:onEnter()
	UIComponent:call("showPopupView", 1)
	self:reqDetail()
    local function updatefunc (dt) 
		if not tolua.isnull(self) then
			self:updateLeftTime(dt)
        end
	end
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
	registerScriptObserver(self, self.onRefreshView, "DBS13RepairDetailView:refresh")
	registerScriptObserver(self, self.onWorldDetail, "GET_WORLD_DETAIL_CMD_BACK")
	registerScriptObserver(self, self.onRefreshView, "msg.build.fixupdate")
end

function DBS13RepairDetailView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	unregisterScriptObserver(self, "DBS13RepairDetailView:refresh")
	unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
	unregisterScriptObserver(self, "msg.build.fixupdate")
end

----------------- DBS13RepairDetailCell start-----------------------
function DBS13RepairDetailCell:create()
    local cell = DBS13RepairDetailCell.new()
	utils.getExtendClass( "Template_ui" ):create(cell,"DBS13RepairDetailCell.ccbi",0,nil,true,{})
    cell:initCell()
    return cell
end

function DBS13RepairDetailCell:initCell()
	self.m_isOpen = false
	self.m_endTime = 0
end

function DBS13RepairDetailCell:refreshCell(data, idx)
	self.m_data = data
    self.m_idx = idx
	self.m_isOpen = data.m_open

	local showMove = false
	if (data.m_state == 0 and data.m_arrivalTime) or data.m_state == 1 or data.m_state == 2 then
		showMove = true
	end
	self.ui.m_moveNode:setVisible(showMove)
	self.ui.m_unUseNode:setVisible(data.m_state == 0 and not data.m_arrivalTime)
	self.ui.m_lockNode:setVisible(data.m_state == 3)

	self.m_endTime = 0
	if data.m_state == 0 then -- 可加入
		self.m_endTime = data.m_arrivalTime
		local str = getLang("53139802", data.m_buildName)
		self.ui.m_tipTxt:setString(str)
	end
	if data.m_state == 1 then -- 修理中
		self.m_endTime = data.m_fixEndTime
	end
	if data.m_state == 3 then -- 锁定
		self.ui.m_scienceTxt:setString(getLang("115219"))
	end

	self.ui.m_moveNode:setPosition(ccp(0, 0))
	self.ui.m_renderBg:setPosition(ccp(14, 0))
	self.ui.m_bgNodee:setPosition(ccp(320, -5))

	self.ui.m_renderBg:setVisible(self.m_isOpen)
	self.ui.m_root:setPosition(ccp(0, 0))
	self.ui.m_renderBg:removeAllChildren()
	if showMove  then
		local picPath = data.m_pic
		if '' == picPath then
			picPath = 'g044.png'
		else
			picPath = picPath .. '.png'
		end
		self.ui.m_headNode:removeAllChildren()
		local info_pic      = picPath
		local info_picVer   = data.m_picVer
		local info_uid      = data.m_uid
		local info_picfraId = data.m_picfraId
		local icon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 94)
		self.ui.m_headNode:addChild(icon)
		self.ui.m_nameTxt:setString(data.m_name)
		local numStr = getLang("108557")..":"..CC_CMDITOA(data.m_num)
		self.ui.m_armyNum:setString(numStr)
		local stateStr = ""
		if data.m_state == 1 then
			stateStr = getLang("115310")
		end
		if data.m_state == 2 then
			stateStr = getLang("115346")
		end
		local now = LuaController:call("getWorldTime")
		if data.m_arrivalTime > now then
			stateStr = getLang("115351")
		end
		self.ui.m_statusTxt:setString(stateStr)
		
		if self.m_isOpen then
			local num = data.m_soldiers and #data.m_soldiers or 0
			local totalNum = num 
			if data.m_dragon then
				totalNum = totalNum + 1
			end
			if data.m_NewGenerals then
				totalNum = totalNum + 1
			end
			local row = math.floor(totalNum/2) + (totalNum%2==0 and 0 or 1)
			local addH = 0
			addH = row * 100 + 20
			self.ui.m_renderBg:setContentSize(CCSize(610, addH+13))
			self.ui.m_moveNode:setPosition(ccp(0, 20))
			self.ui.m_renderBg:setPosition(ccp(14, 35))
			self.ui.m_bgNodee:setPosition(ccp(320, 15))
			local j = 0
			if data.m_dragon then
				local cell = DBS13RepairYuanJunCell.create(1, data.m_dragon)
				local x, y = 20, self.ui.m_renderBg:getContentSize().height - 115
				cell:setPosition(ccp(x, y))
				self.ui.m_renderBg:addChild(cell)
				j = 1
			end
			if data.m_NewGenerals then
				j = j + 1
				local col = j % 2
				local posX = 0 == col and 340 or 20
				local cell = DBS13RepairYuanJunCell.create(2, data.m_NewGenerals)
				local x, y = posX, self.ui.m_renderBg:getContentSize().height - 115
				cell:setPosition(ccp(x, y))
				self.ui.m_renderBg:addChild(cell)
			end
			for i, soldier in ipairs(data.m_soldiers or {}) do
				local cell = DBS13RepairYuanJunCell.create(3, soldier, CCCommonUtilsForLua:call("RACETYPE"))
				local rowIndex = math.floor((i-1+j)/2)
				local col = (i-1+j) % 2
				local posX = 0 == col and 20 or 340
				local x, y = posX, self.ui.m_renderBg:getContentSize().height - 115 - rowIndex * 100
				cell:setPosition(ccp(x, y))
				self.ui.m_renderBg:addChild(cell)
			end
			self.ui.m_root:setPosition(ccp(0, row * 100))
		else
		end
		
		local arowRotate = self.m_isOpen and -90 or 180
		self.ui.m_arrow:setRotation(arowRotate)
	end

end

function DBS13RepairDetailCell:updateTime()
	if not self.m_endTime then return end
	local now = LuaController:call("getWorldTime")
	local leftTime = self.m_endTime - now
	if leftTime > 0 then
		self.ui.m_lbRepairTime:setString(CC_SECTOA(leftTime))
	else
		-- CCSafeNotificationCenter:postNotification("DBS13RepairDetailView:refresh")
		self:unSchedule()
	end
end

function DBS13RepairDetailCell:unSchedule()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function DBS13RepairDetailCell:onEnter()
	self.entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function DBS13RepairDetailCell:onExit() 
    self:unSchedule()
end 
----------------- DBS13RepairDetailCell end-----------------------

----------------- DBS13RepairYuanJunCell start-----------------------
function DBS13RepairYuanJunCell.create(_type, data, raceType)
    local ret = DBS13RepairYuanJunCell.new()
	utils.getExtendClass( "Template_ui" ):create(ret,"DBS13YuanJunSoldierCell.ccbi",0,nil,true,{})
    if ret:initView(_type, data, raceType) then
        return ret
    end
    return nil
end

function DBS13RepairYuanJunCell:initView(_type, data, raceType)
    self.ui.m_icon:removeAllChildren()
	if _type == 1 then -- 龙
		local itemId = data.itemId
		local baseId = CCCommonUtilsForLua:getPropById(itemId, "base_id")
		local name = getLang(CCCommonUtilsForLua:getPropById(baseId, "name")) 
		self.ui.m_nameTxt:setString(name)
		
		local intimacy = tonumber(data.friendShip) 
		local intimacyTotal = tonumber(CCCommonUtilsForLua:getPropById(itemId, "friendship")) 
		local per = 0
		if intimacyTotal > 0 then
			per = intimacy * 100 / intimacyTotal
		end
		local sPer =  math.floor(per).. "%"
		self.ui.m_numTxt:setString(getLang("164330",sPer))
		local picName = CCCommonUtilsForLua:getPropById(baseId, "head_icon")..".png"
		local skinId = data.skinId
		if  skinId ~= "" then 
			local DragonSkinManager = Drequire("game.NewDragon.DragonSkin.DragonSkinManager")
			local name = DragonSkinManager:getSkinName(skinId)
			local pic = DragonSkinManager:getSkinHeadIcon(skinId) 
			if  name and name ~= "" then self.ui.m_nameTxt:setString(getLang(name))  end 
			if pic and pic ~= "" then 
				picName = pic..".png"
			end 
		end 
		local icon = CCLoadSprite:createSprite(picName)
		if icon then 
			icon:setScale(0.7)
			self.ui.m_icon:addChild(icon)
		end 
		local lvStr = "Lv."..CCCommonUtilsForLua:getPropById(itemId, "level")
		local levelLabel = CCLabelIF:call("create","")
		levelLabel:call("setHorizontalAlignment",cc.TEXT_ALIGNMENT_LEFT)
		levelLabel:call("setString",lvStr)
		levelLabel:call("setFontSize",18)
		levelLabel:call("setColor",cc.c3b(236,198,88))
		levelLabel:setPositionY(-30)
		self.ui.m_icon:addChild(levelLabel)
	elseif _type == 2 then -- 英雄
		local itemId = data.generalId
		local name = getLang(CCCommonUtilsForLua:getPropById(itemId, "title")) 
		local num = getLang(CCCommonUtilsForLua:getPropById(itemId, "name"))
		self.ui.m_nameTxt:setString(name)
		self.ui.m_numTxt:setString(num)
		local marchSkinId = data.marchSkinId or ""
		
		local isUseClassicPic = string.isNilOrEmpty(marchSkinId) == true
    	local pic = HeroManager.getHeroHeadPicName(itemId, marchSkinId, isUseClassicPic)
		local icon = CCLoadSprite:call("createSprite",pic)
		self.ui.m_icon:removeAllChildren()
		if icon then 
			icon:setScale(0.7)
			self.ui.m_icon:addChild(icon)
		end 

		local levelLabel = CCLabelIF:call("create","")
		levelLabel:call("setHorizontalAlignment",cc.TEXT_ALIGNMENT_LEFT)
		levelLabel:call("setString","Lv."..data.level)
		levelLabel:call("setFontSize",18)
		levelLabel:call("setColor",cc.c3b(236,198,88))
		levelLabel:setPositionY(-30)
		self.ui.m_icon:addChild(levelLabel)
	elseif _type == 3 then -- 士兵
		local armyId = data.armyId
		local name = ArmyController:call("getArmyNameById", armyId, raceType)
		local icon = ArmyController:call("getArmyIconById", armyId, raceType)
		local count = data.count

		self.ui.m_nameTxt:setString(name)
		self.ui.m_numTxt:setString(CC_CMDITOA(atoi(count)))

		local star = tonumber(data.star or 0)
		local pic = SoldierIconCell:call("create", icon, 88, armyId, true, star)
		if nil ~= pic then
			self.ui.m_icon:addChild(pic)
		end
		local num = CCCommonUtilsForLua:call("getPropById", armyId, "level")
		local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num))
		pic1:setPositionY(-30)
		self.ui.m_icon:addChild(pic1)
	end

    return true
end
----------------- DBS13RepairYuanJunCell end-----------------------

return DBS13RepairDetailView
