-- 巨龙S13世界节点
local DragonBattles13WorldExtNode = class("DragonBattles13WorldExtNode", cc.Layer)
local DBS13BuffIconSmall = class('DBS13BuffIconSmall', CCTableViewCell)
local DragonBattles13ExtBuffCell = class('DragonBattles13ExtBuffCell', CCTableViewCell)
local Utils = Drequire('game.formationTrain.utils.Utils')
local DragonBattleS13BuildBuffController = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController")

function DragonBattles13WorldExtNode:create()
    local node = DragonBattles13WorldExtNode.new()
    utils.getExtendClass( "Template_ui" ):create(node,"DragonBattles13WorldExtNode.ccbi",0,nil,true,{"onClickExpand"})
    if node:initNode() then return node end
end

function DragonBattles13WorldExtNode:ctor() 
    self.m_listDataLeft = {}
    self.m_listDataRight = {}
    self.isExpandLeft = false
    self.isExpandRight = false
end

function DragonBattles13WorldExtNode:initNode()
    CCLoadSprite:call("loadDynamicResourceByName", "skycity_science_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS13BuffIcon_face1")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS13Buff_face")
    self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
    self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
    
    local winSize = cc.Director:getInstance():getIFWinSize()
    self:setAnchorPoint(ccp(0, 1))
    self:ignoreAnchorPointForPosition(false)
    self:setPositionY(winSize.height)

    if CCCommonUtilsForLua:isIosAndroidPad() then self:setScale(2.4) end
   
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
    return true
end

function DragonBattles13WorldExtNode:updateNode()
    self:updateLeftBuffNode()
    self:updateRightBuffNode()
end

function DragonBattles13WorldExtNode:updateLeftBuffNode()
    if not self.m_tableViewLeft then
		self.m_tableViewLeft = Utils.createTableView({parent = self.ui.m_nodeList1, owner = self, direction = cc.SCROLLVIEW_DIRECTION_HORIZONTAL})
    end
    self:initTableView(1)

    self.m_listDataLeft = self:getShowData(1)
    self.ui.m_pLayerColor1:setContentSize(CCSize(#self.m_listDataLeft*35, 35))
    self.ui.m_nodeList1:setContentSize(CCSize(#self.m_listDataLeft*35, 35))
    local dHight = #self.m_listDataLeft*88
    dHight = dHight < 150 and 150 or dHight
    dHight = dHight > 220 and 220 or dHight
    self.ui.m_nodeListDetail1:setContentSize(CCSize(326, dHight))
    self.ui.m_detailBg1:setContentSize(CCSize(326, dHight+#self.m_listDataLeft*10))
    self.ui.m_pBtnBlock1_2:setContentSize(CCSize(326, dHight+#self.m_listDataLeft*10))
   
    self.m_tableViewLeft:setTouchEnabled(#self.m_listDataLeft>=4)
    self.m_tableViewDetail:setTouchEnabled(#self.m_listDataLeft>2)
    local listSize = self.ui.m_nodeListDetail1:getContentSize()
    self.m_tableViewDetail:setViewSize(listSize)
    self.m_tableViewDetail:updateInset()

    self.m_tableViewLeft:reloadData()
    self.m_tableViewDetail:reloadData()

    local isShow = self.isExpandLeft and #self.m_listDataLeft > 0
    self.ui.m_descNode1:setVisible(isShow)
end

function DragonBattles13WorldExtNode:updateRightBuffNode()
    local obing = require("game.dragonBattle.DragonBattleOBController").getInstance():isNewOBOpen()
    self.ui.m_rightNode:setVisible(obing)
    if not obing then
        return
    end
    local _type = 2
    if not self.m_tableViewRight then
		self.m_tableViewRight = Utils.createTableView({parent = self.ui.m_nodeList2, owner = self, direction = cc.SCROLLVIEW_DIRECTION_HORIZONTAL})
    end
    self:initTableView(_type)

    self.m_listDataRight = self:getShowData(_type)
    self.ui.m_pLayerColor2:setContentSize(CCSize(#self.m_listDataRight*35, 35))
    self.ui.m_nodeList2:setContentSize(CCSize(#self.m_listDataRight*35, 35))
    local dHight = #self.m_listDataRight*88
    dHight = dHight < 150 and 150 or dHight
    dHight = dHight > 220 and 220 or dHight
    self.ui.m_nodeListDetail2:setContentSize(CCSize(326, dHight))
    self.ui.m_detailBg2:setContentSize(CCSize(326, dHight+#self.m_listDataRight*10))
    self.ui.m_pBtnBlock2_2:setContentSize(CCSize(326, dHight+#self.m_listDataRight*10))
   
    self.m_tableViewRight:setTouchEnabled(#self.m_listDataRight>=4)
    self.m_tableViewDetailRight:setTouchEnabled(#self.m_listDataRight>2)
    local listSize = self.ui.m_nodeListDetail2:getContentSize()
    self.m_tableViewDetailRight:setViewSize(listSize)
    self.m_tableViewDetailRight:updateInset()

    self.m_tableViewRight:reloadData()
    self.m_tableViewDetailRight:reloadData()

    local isShow = self.isExpandRight and #self.m_listDataRight > 0
    self.ui.m_descNode2:setVisible(isShow)
end

function DragonBattles13WorldExtNode:getShowData(_type)
    local allianceId = ""
    local obing = require("game.dragonBattle.DragonBattleOBController").getInstance():isNewOBOpen()
    if obing then
        local blueAID = GlobalData:call("shared"):getProperty("obAId1") 
        local redAID = GlobalData:call("shared"):getProperty("obAId2") 
        allianceId = _type == 1 and redAID or blueAID
    else
        if _type == 1 then--我方
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            allianceId = playerInfo:call("getAllianceId")
        end
    end
    
    local data = self.ctrl:getAllianceEffsByAid(allianceId, true)
    if _type == 1 then
        table.sort(data, function (a, b)
            return atoi(a.effectStartTime) < atoi(b.effectStartTime)
        end)
    else
        table.sort(data, function (a, b)
            return a.effectStartTime > b.effectStartTime
        end)
    end
    return data
end

function DragonBattles13WorldExtNode:tableCellAtIndex(tab, idx)
    local listData = self.m_listDataLeft
    if tab == self.m_tableViewRight then
        listData = self.m_listDataRight
    end
    local cell = tab:dequeueCell()
    if not cell then
        cell = DBS13BuffIconSmall:create()
    end
    cell:refreshCell(listData[idx+1], idx)
    return cell
end

function DragonBattles13WorldExtNode:numberOfCellsInTableView(tab)
    local listData = self.m_listDataLeft
    if tab == self.m_tableViewRight then
        listData = self.m_listDataRight
    end
    return #listData
end

function DragonBattles13WorldExtNode:cellSizeForTable(tab, idx)
    return 35, 35
end

function DragonBattles13WorldExtNode:initTableView(_type)
    if _type == 1 and not self.m_tableViewDetail then
        self.m_tableViewDetail = cc.TableView:create(self.ui.m_nodeListDetail1:getContentSize())
        self.m_tableViewDetail:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableViewDetail:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableViewDetail:setDelegate()
        self.m_tableViewDetail:registerScriptHandler(function(tab, idx) return self:cellSizeForTable1(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableViewDetail:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex1(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableViewDetail:registerScriptHandler(function(tab) return self:numberOfCellsInTableView1(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_nodeListDetail1:addChild(self.m_tableViewDetail)
    end
    if _type == 2 and not self.m_tableViewDetailRight then
        self.m_tableViewDetailRight = cc.TableView:create(self.ui.m_nodeListDetail2:getContentSize())
        self.m_tableViewDetailRight:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableViewDetailRight:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableViewDetailRight:setDelegate()
        self.m_tableViewDetailRight:registerScriptHandler(function(tab, idx) return self:cellSizeForTable1(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableViewDetailRight:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex1(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableViewDetailRight:registerScriptHandler(function(tab) return self:numberOfCellsInTableView1(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_nodeListDetail2:addChild(self.m_tableViewDetailRight)
    end
end 

function DragonBattles13WorldExtNode:cellSizeForTable1(tab, idx)
    return 326,88
end 

function DragonBattles13WorldExtNode:tableCellAtIndex1(tab, idx)
    local listData = self.m_listDataLeft
    if tab == self.m_tableViewDetailRight then
        listData = self.m_listDataRight
    end
	if idx >= #listData then return end
    local luaIndex = idx +1 
	local itemData = listData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = DragonBattles13ExtBuffCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function DragonBattles13WorldExtNode:numberOfCellsInTableView1(tab)
     local listData = self.m_listDataLeft
    if tab == self.m_tableViewDetailRight then
        listData = self.m_listDataRight
    end
    return #listData
end 

function DragonBattles13WorldExtNode:onSceneChanged(sceneId)
    self:updateNode()
end

function DragonBattles13WorldExtNode:onClickExpand(pSender, event)
    local tag = pSender:getTag()
    if tag == 1 then
        if #self.m_listDataLeft <= 0 then return end
        self.isExpandLeft = not self.isExpandLeft
        self:updateLeftBuffNode()
    elseif tag == 2 then
        if #self.m_listDataRight<= 0 then return end
        self.isExpandRight = not self.isExpandRight
        self:updateRightBuffNode()
    end
end

function DragonBattles13WorldExtNode:onEnterFrame()
end

function DragonBattles13WorldExtNode:onEnter()
    self:updateNode()
    self:onEnterFrame()
    local function updatefunc (dt) self:onEnterFrame(dt) end
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)

    registerScriptObserver(self, self.updateNode, "msg_EffectBuff_update")
    registerScriptObserver(self, self.updateNode, "msg_DBBuff_effectEndTime")
end

function DragonBattles13WorldExtNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)

    unregisterScriptObserver(self, "msg_EffectBuff_update")
    unregisterScriptObserver(self, "msg_DBBuff_effectEndTime")
end

function DragonBattles13WorldExtNode:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattles13WorldExtNode:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end

	self.isExpandLeft = false
    self.ui.m_descNode1:setVisible(self.isExpandLeft)
    self.isExpandRight = false
    self.ui.m_descNode2:setVisible(self.isExpandRight)
end

----------------- DBS13BuffIconSmall start-----------------------
function DBS13BuffIconSmall:create()
    local cell = DBS13BuffIconSmall.new()
    cell:initCell()
    return cell
end

function DBS13BuffIconSmall:initCell()
	self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
	self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()

    local itemsize = cc.size(35,35)
    local node = cc.Node:create()
    node:setContentSize(itemsize)
    
    local itemSpr = CCLoadSprite:call("createSprite", "db_bufficon_1.png")
    itemSpr:setTag(1)
    node:addChild(itemSpr)
    itemSpr:setPosition(cc.p(itemsize.width/2,itemsize.height/2)) 
    self:addChild(node)
    self.itemSpr = itemSpr

    self.effectEndTime = 0
    registerNodeEventHandler(self)
end

function DBS13BuffIconSmall:refreshCell(info, idx)
    self.m_info = info
	self.m_idx = idx
    local cfg = self.dbs13ctrl:getConfigModel():getDragonBuffCfgById(info.buffId) or {}
    self.m_buffCfg = cfg
    if table.isNilOrEmpty(info) or table.isNilOrEmpty(self.m_buffCfg) then
        return
    end
    local frame = CCLoadSprite:call("getSF", cfg.icon..'.png')
    if frame then
        self.itemSpr:setSpriteFrame(frame)
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.itemSpr, 34, true)
    end
end

function DBS13BuffIconSmall:updateEffectTime()
	if not self.m_info or not self.effectEndTime then return end
    if self.m_info.effectType ~= "1" then return end
	local leftTime = self.effectEndTime - getWorldTime()
	if leftTime > 0 then
		self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
	end
end

function DBS13BuffIconSmall:updateStamp()
    local leftTime = self.effectEndTime - getWorldTime()
    if leftTime >= 0 then
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(self.m_buffInfo.buffId), "buffId")
        dict:setObject(CCString:create(self.m_buffCfg.skill_type), "skillType")
        CCSafeNotificationCenter:postNotification("msg_DBBuff_effectEndTime",dict)
    end
end

function DBS13BuffIconSmall:onEnter()
    self:updateEffectTime()
end

function DBS13BuffIconSmall:onExit()
	if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end
----------------- DBS13BuffIconSmall end-----------------------

----------------- DragonBattles13ExtBuffCell start-----------------------
function DragonBattles13ExtBuffCell:create()
    local cell = DragonBattles13ExtBuffCell.new()
    CCBLoadFile('DragonBattles13ExtBuffCell', cell)
    cell:initCell()
    return cell
end

function DragonBattles13ExtBuffCell:initCell()
	self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
	self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
    
    self.m_totalNum = 0
    self.effectEndTime = 0
    registerNodeEventHandler(self)
end

function DragonBattles13ExtBuffCell:refreshCell(idx,info)
    self.m_buffInfo = info
	self.m_idx = idx
    self.showType = info.showType or 1
    self.effectEndTime = GlobalDataCtr.changeTime(atoi(info.effectEndTime)/1000)
    local cfg = self.dbs13ctrl:getConfigModel():getDragonBuffCfgById(info.buffId)
    if table.isNilOrEmpty(cfg) then
        return
    end
    self.m_node1:setVisible(self.showType == 1)
    self.m_node2:setVisible(self.showType == 2)
    local m_lbName = self["m_lbName"..self.showType]
    m_lbName:setString(getLang(cfg.name))
    local m_icon = self["m_icon"..self.showType]
    local frame = CCLoadSprite:call("getSF", cfg.icon..'.png')
    if frame then
        m_icon:setSpriteFrame(frame)
        CCCommonUtilsForLua:call("setSpriteMaxSize", m_icon, 34, true)
    end
    
    local playerInfo = GlobalData:call("getPlayerInfo")
    local selfAllianceId = playerInfo:call("getAllianceId")
    local targetType = atoi(info.targetType) or 0
    local targetTypePic = "db_buff_icon_build"
    local m_posNode = self["m_posNode"..self.showType]
    m_posNode:removeAllChildren()
    for i=1,2 do
        local m_iconAll = self["m_iconAll"..i]
        m_iconAll:setVisible(targetType == DragonBattleS13BuildBuffController.TargetType.SelfCampAllPlayer or targetType == DragonBattleS13BuildBuffController.TargetType.EnemyCampAllPlayer)
        self["m_lbPosMar"..i]:setVisible(false)
    end
    local nameWidth = m_lbName:getContentSize().width
    if targetType ~= DragonBattleS13BuildBuffController.TargetType.Build then
        --0 红 1 蓝
        local campType,campname = self.dbs13ctrl:getCampTypeByAId(selfAllianceId)
        local isSelf = targetType == DragonBattleS13BuildBuffController.TargetType.SelfCampAllPlayer 
            or targetType == DragonBattleS13BuildBuffController.TargetType.SelfCampOnePlayer
        targetTypePic = (isSelf and campType== 0) and "db_buff_camp_r" or "db_buff_camp_b"
        if not isSelf then
            targetTypePic = campType == 0 and "db_buff_camp_b" or "db_buff_camp_r"
        end
        if targetType == DragonBattleS13BuildBuffController.TargetType.SelfCampOnePlayer or targetType == DragonBattleS13BuildBuffController.TargetType.EnemyCampOnePlayer then
            local name = info.userName or ""
            local lbPosMar = self["m_lbPosMar"..self.showType]
            lbPosMar:setString(name)
            lbPosMar:setVisible(true)
            local posX = m_lbName:getPositionX()+nameWidth+5+self["m_lbPos"..self.showType]:getContentSize().width*0.5
            if self.showType == 2 then
                posX = m_lbName:getPositionX()-nameWidth-5-self["m_lbPos"..self.showType]:getContentSize().width*0.5
            end
            lbPosMar:setPositionX(posX)
        end
    else
        local posStr = ""
        local point = nil
        local buildId = info.targetId
        local _cfg = self.dbs13ctrl:getConfigModel():getDragonnBuildCfgById(buildId)
        if _cfg and _cfg.location then
            local locationTbl = string.split(_cfg.location, ";")
            posStr = _cfg and string.format("(X:%d,Y:%d)", locationTbl[1],locationTbl[2]) or ""
            point = ccp(atoi(locationTbl[1]),atoi(locationTbl[2]))
        end
        local hyperText = "<s 18><c 12c326ff><h " .. posStr .. "@1>"
        local pLabel = IFHyperlinkText:call("create", hyperText, cc.size(130,0), true)
        local function onRegisterHyper()
            if point then
                WorldMapView:call("gotoTilePoint", point)
            end
        end
        local _handler = luaRegisterHandler(onRegisterHyper)
        pLabel:call("SetHyperlinkTextClickLuaCallback", _handler)
        m_posNode:addChild(pLabel)
        self["m_lbPos"..self.showType]:setString(posStr)
        local posX = m_lbName:getPositionX()+nameWidth+5+self["m_lbPos"..self.showType]:getContentSize().width*0.5
        if self.showType == 2 then
            posX = m_lbName:getPositionX()-nameWidth-5-self["m_lbPos"..self.showType]:getContentSize().width*0.5
        end
        m_posNode:setPositionX(posX)
    end
    local frameTargetType = CCLoadSprite:call("getSF", targetTypePic..'.png')
    if frameTargetType then
        self["m_targetTypeSpr"..self.showType]:setSpriteFrame(frameTargetType)
    end
    self["m_targetTypeSpr"..self.showType]:setVisible(true)
    self:updatePro()
end

function DragonBattles13ExtBuffCell:updatePro()
    local per = 0
    local curNum = 0
	-- local num = string.format("%.0f", per * 100) .. "%"
    if self.m_buffInfo.effectType == "1" then
        curNum = self.effectEndTime - getWorldTime()
        self.m_totalNum = (atoi(self.m_buffInfo.effectEndTime) - atoi(self.m_buffInfo.effectStartTime))/1000
    elseif self.m_buffInfo.effectType == "2" then --计数
        self.m_totalNum = atoi(self.m_buffInfo.effectMaxCount)
        curNum = self.m_totalNum - atoi(self.m_buffInfo.effectCount)
        self["m_proLabel"..self.showType]:setString(tostring(curNum) .. '/' .. tostring(self.m_totalNum))
    end
    per = curNum / self.m_totalNum
    per = per > 1 and 1 or per
	self["m_proSprite"..self.showType]:setScaleX(per)
end

function DragonBattles13ExtBuffCell:updateEffectTime()
	if not self.m_buffInfo or not self.effectEndTime then return end
    if self.m_buffInfo.effectType ~= "1" then return end
    self["m_proLabel"..self.showType]:setString("")
	local leftTime = self.effectEndTime - getWorldTime()
	if leftTime > 0 then
		self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
	end
end

function DragonBattles13ExtBuffCell:updateStamp()
    local leftTime = self.effectEndTime - getWorldTime()
    self:updatePro(leftTime)
    if leftTime >= 0 then
        self["m_proLabel"..self.showType]:setString(CC_SECTOA(leftTime))
    else
		self["m_proLabel"..self.showType]:setString("")
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function DragonBattles13ExtBuffCell:onEnter()
    self:updateEffectTime()
end

function DragonBattles13ExtBuffCell:onExit()
	if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end
----------------- DragonBattles13ExtBuffCell end-----------------------

return DragonBattles13WorldExtNode