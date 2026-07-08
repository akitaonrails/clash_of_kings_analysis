
-- wwb

local AllianceHospitalPopupView = class("AllianceHospitalPopupView", function (  )
	   return PopupBaseView:call("create")
	end)

local AllianceHospitalDetailCell = class("AllianceHospitalDetailCell", function ()
	   return cc.TableViewCell:create()
	end)

local AllianceHospitalSoldierCell = class("AllianceHospitalSoldierCell", function()
        return cc.TableViewCell:create()
    end)

MSG_ALLIANCE_HOSPITAL_CELL_CLICK = 'MSG_ALLIANCE_HOSPITAL_CELL_CLICK'

function AllianceHospitalPopupView.create (uid, point)
	local view = AllianceHospitalPopupView.new(uid, point)
    Drequire("game.allianceTerritory.TerritoryInfoDetailView_lua_ui"):create(view, 0)
    if view:initView() then
        return view
    end
  	return nil
end

--构造
function AllianceHospitalPopupView:ctor (uid, point)
	Drequire('game.allianceTerritory.AllianceHospitalController')
    self.m_uid = uid
    self.m_point = point
	self.ctl = AllianceHospitalController.getInstance()
	self.worldCtl = WorldController:call("getInstance")
	self.m_tableView = nil
end

--初始化
function AllianceHospitalPopupView:initView ()
	self:init(true, 0)
	
	local winsize = cc.Director:getInstance():getIFWinSize()

	local function numberOfGridsInCell( tab )
		return 1
	end

    CCLoadSprite:call('doResourceByCommonIndex', 7, true)
    CCLoadSprite:call('doResourceByCommonIndex', 504, true)
    CCLoadSprite:call('doResourceByCommonIndex', 500, true)
    CCLoadSprite:call('doResourceByCommonIndex', 204, true)

    self:setIsHDPanel(true)

    local extH = self:getExtendHeight()
    self.ui.m_infoList:setPositionY(self.ui.m_infoList:getPositionY() - extH)
    self.ui.m_infoList:setContentSize(CCSize(self.ui.m_infoList:getContentSize().width, self.ui.m_infoList:getContentSize().height + extH))
    self.ui.m_bottomNode:setPositionY(self.ui.m_bottomNode:getPositionY() - extH)
    self.ui.m_bgNode:setPositionY(self.ui.m_bgNode:getPositionY() - extH)
    
    if CCCommonUtilsForLua:isFunOpenByKey("alliance_hospital_show") then
        self.ui.m_cancelBtn:setVisible(true)
        CCCommonUtilsForLua:call('setButtonTitle', self.ui.m_cancelBtn, _lang('135004')) -- 取消治疗
        self.ui.m_withdrawBtn:setPositionX(175)

        local qid = QueueController:call("getInstance"):call("getMinTimeQidByType", QueueType.TYPE_ALLIANCE_HOSPITAL)

        self.ui.m_cancelBtn:setEnabled(qid ~= QID_MAX)

    else
        self.ui.m_cancelBtn:setVisible(false)

    end


    CCCommonUtilsForLua:call('setButtonTitle', self.ui.m_withdrawBtn, _lang('115343'))
    self.ui.m_withdrawBtn:setVisible(true)
    -- self.ui.m_withdrawBtn:setEnabled(false)
    -- self.ui.m_lvLabel:setString(_lang_1("107005", CC_ITOA(m_cityInfo.level)))
    -- self:addLoadingAni()
    
    self.ui.m_statLabel:setString(_lang('4501006')) -- 伤病概况
    self.ui.m_tipsLabel:setString(_lang('4501008')) -- 一旦联盟医院被拆除，所有在医院接受治疗的伤兵将会死亡
    self.ui.m_woundLabel:setString(_lang('102186')) -- 伤兵数
    self.ui.m_membersLabel:setString(_lang('4501007')) -- 领主数量

    CCCommonUtilsForLua:call('makeBatchBG', self.ui.m_bgNode, cc.Director:getInstance():getIFWinSize(), ccp(0, 0), 1)
    
    require "game.particle.ParticleFireAni"
    local par = ParticleFireAni:create()
    self.ui.m_fireNode1:addChild(par)
    
    local par2 = ParticleFireAni:create()
    self.ui.m_fireNode2:addChild(par2)
    
    local picStr = 'territory_hospital0.png';
    local picSprite = CCLoadSprite:call('createSprite', picStr)
    if CCCommonUtilsForLua:call('isIosAndroidPad') then
        picSprite:setScale(1)
    end
    if picSprite then
        self.ui.m_picNode:addChild(picSprite)
    end

    self.m_tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, cell) self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_infoList:addChild(self.m_tableView)

	self:setIsHDPanel(true)
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
	 	local winsize = cc.Director:getInstance():getIFWinSize()
	 	self:setScale(winsize.width/640)
	 	self.ui.m_infoList:setContentSize(CCSize(640,562))
	 	self.ui.m_infoList:setPositionY(100)
	end
	return true
end

function AllianceHospitalPopupView:onTouchBegan(x, y)
	-- return true
end

function AllianceHospitalPopupView:onTouchEnded(x, y)
	MyPrint("AllianceHospitalPopupView:onTouchEnded")
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end
end

-- 取消治疗
function AllianceHospitalPopupView:onCancelClick (pSender, event)

    local function fun()

        local qid = QueueController:call("getInstance"):call("getMinTimeQidByType", QueueType.TYPE_ALLIANCE_HOSPITAL)
        if qid == QID_MAX then
            return false
        end

        local quuid = QueueController:call("getQueueInfoByQid", qid):getProperty("uuid")

        --Dprint("@@ onCancelClick" , qid, quuid)
        local cmd = Drequire("game/allianceTerritory/AllianceHospitalCannelCmd"):create(quuid, function (tbl)
            --Dprint("@@ onCancelClick rev")
            --dump(tbl, "@@ onCancelClick")

            --"@@ onCancelClick" = {
            --    "_cok_"      = "862882000283"
            --    "addingTime" = "1523864432"
            --    "honor"      = "316911"
            --    "hospital" = {
            --        1 = {
            --            "dead" = "20000"
            --            "id"   = "107003"
            --        }
            --    }
            --    "infoDic" = {
            --        "quid" = "cd258c5ec62941d982c90ca3d8876107"
            --    }
            --    "queue" = {
            --        "endTime"    = "0"
            --        "itemObj" = {
            --            }
            --        "qid"        = "1"
            --        "startTime"  = "0"
            --        "totalTime"  = "0"
            --        "type"       = "32"
            --        "updateTime" = "0"
            --        "uuid"       = "cd258c5ec62941d982c90ca3d8876107"
            --    }
            --}
            local queue = tbl.queue
            if queue then
                local curQueueInfo = self.ctl:getCureQueueInfo()
                curQueueInfo:setProperty("startTime",queue.startTime )
                curQueueInfo:setProperty("totalTime",queue.totalTime )
                curQueueInfo:setProperty("finishTime",queue.updateTime )
                curQueueInfo:setProperty("endTime",queue.endTime )
            end

            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local allianceInfo = playerInfo:getProperty("allianceInfo")
            allianceInfo:setProperty('accPoint', tbl.honor)

            if tbl.hospital then
                self.ctl:handlePushTreated(tbl)
            end

            self.ui.m_cancelBtn:setEnabled(false)


            CCCommonUtilsForLua:call("flyHint", "", getLang("135004"), getLang("4501028"))

        end)
        cmd:sendAndRelease()
    end

    YesNoDialog:call("show", getLang("135009") .. "\n\n" .. getLang("4501016"), cc.CallFunc:create(fun)) --160639=该活动需要您的城堡到达{0}以上
    return
end

--创建下边的任务控件
function AllianceHospitalPopupView:reloadTaskTable()
	self.m_tableView:reloadData()
end

function AllianceHospitalPopupView:refreshFromData ()
    MyPrint('AllianceHospitalPopupView:refreshFromData')

    self.ui.m_numWoundLabel:setString(self.ctl.numWound)
    self.ui.m_numMembersLabel:setString(#(self.ctl.allianceTreatArr))

    self.m_tableView:reloadData()
end

function AllianceHospitalPopupView:onEnter ()
	MyPrint('AllianceHospitalPopupView:onEnter')
	
	self:setTitleName(_lang("4501000"))
    
    local function refreshFromData (ref)
        if ref then
            local idx = ref:getValue()
            self.ctl.allianceTreatArr[idx].isOpen = not self.ctl.allianceTreatArr[idx].isOpen
        end
        self:refreshFromData()
    end
    local handler = self:registerHandler(refreshFromData)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "AllianceHospitalPopupView:refresh")
    
    self.ctl:requestData()
	self:scheduleLogic()
	self.scheduleEntry = self:getScheduler():scheduleScriptFunc(function ()
        self:scheduleLogic()
    end, 1.0, false)
    MyPrint('AllianceHospitalPopupView:onEnter self.scheduleEntry', self.scheduleEntry)
end

function AllianceHospitalPopupView:onExit ()
	MyPrint('AllianceHospitalPopupView:onExit')

    CCSafeNotificationCenter:unregisterScriptObserver(self, "AllianceHospitalPopupView:refresh")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "AllianceHospitalPopupView:hospitalCheck")

	self:getScheduler():unscheduleScriptEntry(self.scheduleEntry)
end

function AllianceHospitalPopupView:scheduleLogic ()
	MyPrint('AllianceHospitalPopupView:scheduleLogic')
end

--tabview  callback {
function AllianceHospitalPopupView:cellSizeForTable (view, idx)
	if idx == nil then 
		return 0, 0
	end

    idx = idx + 1
    MyPrint('AllianceHospitalPopupView:cellSizeForTable', idx)
    if idx > #self.ctl.allianceTreatArr then
        return 0, 0
    end
    local treatInfo = self.ctl.allianceTreatArr[idx]
    if treatInfo.isOpen then -- if open
    -- if false then -- if open
        local num = #treatInfo.hospital
        local row = math.ceil(num / 2)
        local addH = row * 100
        MyPrint('AllianceHospitalPopupView:cellSizeForTable', row, addH)
        return 620, 135 + addH
    end
    return 620, 135
end

function AllianceHospitalPopupView:tableCellAtIndex (view, idx)
    idx = idx + 1
    MyPrint("AllianceHospitalPopupView:tableCellAtIndex", idx)
	local arr = self.ctl.allianceTreatArr
	if idx > #arr then
		MyPrint("XYLUA: LenError",idx, #arr)
	 	return nil
	end
	
	local cell = view:dequeueCell()
	if cell ~= nil then
		cell:setData(idx, arr[idx])
	 else
	 	cell = AllianceHospitalDetailCell.create(idx, arr[idx])
	 end

	return cell
end

function AllianceHospitalPopupView:numberOfCellsInTableView (view)
	if not self.ctl.allianceTreatArr then
		return 0
	end
	return #(self.ctl.allianceTreatArr)
end

function AllianceHospitalPopupView:tableCellTouched (view, cell)
    MyPrint('AllianceHospitalPopupView:tableCellTouched')
    CCSafeNotificationCenter:postNotification('AllianceHospitalPopupView:refresh', CCInteger:create(cell.m_idx))
end

function AllianceHospitalPopupView:onWithdrawClick ()
    MyPrint('AllianceHospitalPopupView:onWithdrawClick', self.m_uid, self.m_point)
    local function confirm()
        MyPrint('AllianceHospitalPopupView:onWithdrawClick confirm')
        self.ctl:disassemble(self.m_uid, self.m_point)
        self:closeSelf()
    end
    YesNoDialog:show(_lang("4501008"), confirm)
end

----------------------------------------------------------------

function AllianceHospitalDetailCell.create (idx, data)
	local view = AllianceHospitalDetailCell.new()
    Drequire("game.allianceTerritory.TerritoryInfoDetailCell_lua_ui"):create(view, 0)
    if view:initView(idx, data) then
        return view
    end
  	return nil
end

function AllianceHospitalDetailCell:ctor ()
	self.ctl = AllianceHospitalController.getInstance()
    MyPrint("AllianceHospitalDetailCell")

	local function onNodeEvent (event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	
	self:registerScriptHandler(onNodeEvent)
end

function AllianceHospitalDetailCell:initView (idx, data)
	self:setData(idx, data)
	return true
end

function AllianceHospitalDetailCell:onEnter ()
    local sz = self.ui.m_clickArea:getContentSize()
    dump(sz, 'AllianceHospitalDetailCell:setContentSize')
    -- self.touchlayer:setContentSize(cc.size(600, 100))
end

function AllianceHospitalDetailCell:onExit ()
end

function AllianceHospitalDetailCell:setData (idx, data)
    self.m_idx = idx
	self.ui.m_nameTxt:setString(data.name)

    local picPath = data.pic
    if '' == picPath then
        picPath = 'g044.png'
    else
        picPath = picPath .. '.png'
    end

    local icon = CCLoadSprite:call("createSprite", picPath, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 104, true)
    self.ui.m_headNode:addChild(icon)

    local picVer = data.picVer
    if (CCCommonUtilsForLua:call('isUseCustomPic', picVer)) then
        self.m_headImgNode = HFHeadImgNode:call('create')

        local uid = data.uid
        local picUrl = CCCommonUtilsForLua:call('getCustomPicUrl', uid, picVer)
        self.m_headImgNode:call('initHeadImgUrl2', self.ui.m_headNode, picUrl, 1.0, 104, true)
    end

    self.ui.m_armyNum:setString(_lang_1('138097', tostring(data.total)))

    self.ui.m_renderBg:setVisible(data.isOpen)
    if data.isOpen then
        self.ui.m_renderBg:removeAllChildren()
        local row = math.ceil(#data.hospital/2)
        self.ui.m_renderBg:setContentSize(CCSize(620, row * 100 + 20))
        self.ui.m_arrow:setRotation(-90)
        local i = 0
        for k,army in pairs(data.hospital) do
            local cell = AllianceHospitalSoldierCell.create(3, army, CCCommonUtilsForLua:call("RACETYPE"))
            -- local cell = CCLoadSprite:call('createSprite', "icon_kuang.png")
            local rowIndex = math.floor(i / 2)
            local col = i % 2
            local x, y = (0 == col and 20 or 340), self.ui.m_renderBg:getContentSize().height - 110 - rowIndex * 100
            if CCCommonUtilsForLua:call('isIosAndroidPad') then
                -- x, y = (0 == col and 40 or 680), self.ui.m_renderBg:getContentSize().height - 220 - rowIndex * 200
            end
            MyPrint('AllianceHospitalSoldierCell x y', army.armyId, x, y)
            cell:setPosition(x, y)
            self.ui.m_renderBg:addChild(cell)
            i = i + 1
        end
        MyPrint('AllianceHospitalDetailCell:setData', idx, 0, math.ceil(#data.hospital/2) * 100)
        self.ui.m_root:setPosition(0, row * 100)
    else
        self.ui.m_arrow:setRotation(180)
        self.ui.m_root:setPosition(0, 0)
    end
end

function AllianceHospitalDetailCell:onTouchBegan (x, y)
	--MyPrint("AllianceHospitalDetailCell:onTouchBegan")
	self.startTouchPt = cc.p(x, y)
    if isTouchInside(self.ui.m_arrow, x, y) then
        return true
    end
	if isTouchInside(self.ui.m_clickArea, x ,y) then
		return true
	end

	return false
end

function AllianceHospitalDetailCell:onTouchEnded (x, y)
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
    local touchEndPt = cc.p(x, y)
	if cc.pGetDistance(touchEndPt, self.startTouchPt) > dis then
		return
	end

    MyPrint('AllianceHospitalDetailCell:onTouchEnded', x, y, self.m_idx)
    if isTouchInside(self.ui.m_clickArea, x, y) or isTouchInside(self.ui.m_arrow, x, y) then
        CCSafeNotificationCenter:postNotification('AllianceHospitalPopupView:refresh', CCInteger:create(self.m_idx))
    end
end

---------------------------------

function AllianceHospitalSoldierCell.create (type, data, raceType)
    local ret = AllianceHospitalSoldierCell.new()
    Drequire("game.allianceTerritory.AllianceHospitalSoldierCell_ui"):create(ret)
    if ret:initView(type, data, raceType) then
        return ret
    end
    return nil
end

function AllianceHospitalSoldierCell:ctor ()
    self.ctl = AllianceHospitalController.getInstance()

    MyPrint("AllianceHospitalSoldierCell")
end

function AllianceHospitalSoldierCell:initView (type, data, raceType)
    -- dump(data, )
    -- self.m_type = type
    self.ui.m_icon:removeAllChildren()
    -- 士兵
    local armyId = data.armyId
    local name = ArmyController:call("getArmyNameById", armyId, raceType)
    MyPrint('Soldier name', name)
    local icon = ArmyController:call("getArmyIconById", armyId, raceType)
    local count = data.count

    self.ui.m_nameTxt:setString(name)
    self.ui.m_numTxt:setString(CC_CMDITOA(count))

    local star = tonumber(data.star or 0)
    local pic = SoldierIconCell:call("create", icon, 88, armyId, true, star)
    if nil ~= pic then
        self.ui.m_icon:addChild(pic)
    end
    local num = CCCommonUtilsForLua:call("getPropById", armyId, "level")
    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num))
    self.ui.m_levelNode:addChild(pic1)

    return true
end

return AllianceHospitalPopupView

