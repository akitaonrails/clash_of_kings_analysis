require("game.protector.ProtectorController")

ProtectorDetailView = class("ProtectorDetailView", function (  )
	return PopupBaseView:call("create")
end)
ProtectorDetailSoldierCell = class("ActivityProtectorSoldierCell", function (  )
    return cc.Node:create()
end)

function ProtectorDetailView.create( index )
	local ret = ProtectorDetailView.new(index)
    if ret:initView() == false then
        ret = nil 
    end
    return ret
end

function ProtectorDetailView:ctor( index )
    MyPrint("ProtectorDetailView:ctor", index)
	self.m_index = index
	self.m_defensorId = ""
end

function ProtectorDetailView:getCityInfo(  )
	if nil == self.m_index then
		return nil
	end
	return WorldController:call("getCityInfoByIndex", self.m_index)
end

function ProtectorDetailView:getProtectorInfo(  )
	return ProtectorController.getInstance():getProtectorInfoById(self.m_defensorId)
end

function ProtectorDetailView:initView(  )
    MyPrint("ProtectorDetailView:initView")
	self:init(true, 0)
	self:setHDPanelFlag(true)

	local info = self:getCityInfo()
	if nil == info then
        MyPrint("cityInfo null !!!")
		return false
	end
	local dic = info:call("getLuaData")
    if nil == dic then
        return false
    end
    self.m_defensorId = dic:valueForKey("di"):getCString()
    MyPrint("self.m_defensorId", self.m_defensorId)
    local dinfo = self:getProtectorInfo()
    MyPrint("dinfo .. ", dinfo)
    dump(dinfo, "dinfo")
    if nil == dinfo then
    	return false
    end


	local winsize = cc.Director:getInstance():getIFWinSize()

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ActivityProtectorInfoView.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        MyPrint("node == nil")
        return false
    end

    self:setContentSize(node:getContentSize())
    self:addChild(node)

    local height = 0
    local totalH = winsize.height
    local dh = winsize.height - node:getContentSize().height
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	totalH = winsize.height / 2.4
        dh = dh / 2.4
    end
    while math.abs(height) < totalH do
    	local spr = CCLoadSprite:call("createSprite", "technology_09.png")
    	spr:setAnchorPoint(cc.p(0, 1))
    	spr:setPositionX(0)
    	spr:setPositionY(height)
    	self.m_bgNode:addChild(spr)
    	height = height - spr:getContentSize().height
    end

    self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() - dh)
    self.m_listNode:setPositionY(self.m_listNode:getPositionY() - dh)
    self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height + dh))

    local minfo = dinfo:getMonsterInfo()
    MyPrint("minfo ", minfo)
    if nil == minfo then
        return false
    end
    local frame = minfo:call("getBustFrame")
    if nil ~= frame then
        local sprite = cc.Sprite:createWithSpriteFrame(frame)
        CCCommonUtilsForLua:call("setSpriteMaxSize", sprite, 150, true)
        sprite:setAnchorPoint(cc.p(0.5, 0.5))
        self.m_picNode:addChild(sprite)
    end
    
    local uid = dic:valueForKey("uid"):getCString()
    local uname = dic:valueForKey("n"):getCString()
    local pic = dic:valueForKey("pic"):getCString()
    local picVer = 0
    if dic:objectForKey("picVer") then
        picVer = dic:objectForKey("picVer"):getValue()
    end
    local allianceId = dic:valueForKey("a"):getCString()
    

    self.m_buffLabel = {}
    self.m_buffLabel[1] = self.m_buffLabel1
    self.m_buffLabel[2] = self.m_buffLabel2
    self.m_buffLabel[3] = self.m_buffLabel3
    self.m_buffLabel[4] = self.m_buffLabel4

    local cnt = dinfo:getBuffCnt()
    cnt = math.min(4, cnt)
    for i=1,cnt do
    	local binfo = dinfo:getBuffInfoByIdx(i)
    	self.m_buffLabel[i]:setString(binfo:getShowDialog() .. "  " .. binfo:getEffValueStr())
    end

    -- 152236  增益状态：
    self.m_label1:setString(getLang("152236"))
    self.m_nameTxt:setString(uname)
    -- self.m_armyNum:setString(CC_CMDITOA(count))
    -- self.m_armyNum:setString(CC_CMDITOA(0))
    self.m_statusTxt:setString(getLang("115346"))
    -- 152238  人偶剩余存在时间：{0}
    self.m_timeDesLabel:setString(getLang("152238", ""))
    -- 152239  守卫人偶战斗中不会出现死兵
    self.m_tipsLabel:setString(getLang("152239"))

    self.m_icon:removeAllChildren()
    local picPath = pic
    if (picPath == "") then
        picPath = "g044.png"
    else
        picPath = picPath .. ".png"
    end
    local icon = CCLoadSprite:createSprite(picPath, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 136, true)
    self.m_icon:addChild(icon)
    if (CCCommonUtilsForLua:call("isUseCustomPic", picVer)) then
        self.m_headImgNode = HFHeadImgNode:call("create")
        local picUrl = CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer)
        self.m_headImgNode:call("initHeadImgUrl2", self.m_icon, picUrl, 1.0, 136, true)
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    local myAllianceId = playerInfo:call("getAllianceId")

    MyPrint("uid .. ", uid)
    MyPrint("myUid .. ", myUid)
    local bSelf = uid == myUid
    MyPrint("bSelf ", bSelf)
    local bMyMember = myAllianceId == allianceId and allianceId ~= ""
    self.bFriend = bSelf or bMyMember

    local marchUuid = ""
    local function func( marchInfo )
        MyPrint("hahahahah ", marchInfo)
        MyPrint("stateType  ", marchInfo:getProperty("stateType"))
        if marchInfo:getProperty("stateType") == MarchStateType.StateOccupy
            and marchInfo:getProperty("endPointIndex") == self.m_index
            then
            marchUuid = marchInfo:getProperty("uuid")
            return false
        end

        return true
    end
    local handler = self:registerHandler(func)
    WorldController:call("dumpMarchInfosForLua", handler)
    MyPrint("marchUuid :: ", marchUuid)
    if marchUuid ~= "" then
        -- 请求部队详情
        local MarchCmd = require("game.command.WorldMarchDetailUpdateCommand")
        local cmd = MarchCmd:create(marchUuid)
        cmd:putParam("uid",CCString:create(uid))
        cmd:send()

        -- 115346=驻防中
        self.m_staetLabel:setString(getLang("115346"))
        self.m_userNode:setVisible(true)
    else
        -- 115308    未驻防
        self.m_staetLabel:setString(getLang("115308"))
        self.m_userNode:setVisible(false)
    end

    local count = 0
    if dic:objectForKey("sn") then
        count = dic:objectForKey("sn"):getValue()
    end
    self.m_armyNum:setString(CC_CMDITOA(count))

    self.m_data = {}

    local view = cc.ScrollView:create()
    view:setViewSize(self.m_listNode:getContentSize())
    view:setContentSize(self.m_listNode:getContentSize())
    view:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_listNode:addChild(view)
    self.m_scrollView = view
    self.m_scrollView:setContentSize(self.m_listNode:getContentSize())

    self.m_marchNode = cc.Node:create()
    self.m_scrollView:addChild(self.m_marchNode)

    -- 152241  {0}的{1}
    self:call("setTitleName", getLang("152241", uname, minfo:call("getName")))

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

	return true
end

function ProtectorDetailView:onEnter(  )


    self:onEnterFrame()
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
        self:onEnterFrame()
    end, 1.0, false))



    local function onGetMarchDataBack( ref )
        MyPrint("onGetMarchDataBack")
        if self.bFriend ~= true then
            return
        end
        self:onGetMarchData(ref)

    end
    local handler1 = self:registerHandler(onGetMarchDataBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "GET_MARCH_DETAIL_UPDATE_COMMAND")
end

function ProtectorDetailView:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.entry)

    CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_MARCH_DETAIL_UPDATE_COMMAND")
end

function ProtectorDetailView:onGetMarchData( ref )
    if nil == ref then
        return
    end
    
    self.m_data = {}

    local cnt = 0

    -- (sfs_object) newGeneral: 
        -- (int) level: 1
        -- (utf_string) userId: 1429879570000146
        -- (utf_string) generalId: 53500

    local hero = ref:objectForKey("newGeneral")
    if nil ~= hero then
        local generalId = hero:valueForKey("generalId"):getCString()
        if generalId ~= "" then
            local data = {}
            data.generalId = generalId
            data.level = hero:valueForKey("level"):intValue()
            data.type = "hero"
            self.m_data[#self.m_data + 1] = data
            cnt = cnt + 1
        end
    end

    local petData = ref:objectForKey("petDragon")
    if nil ~= petData then
        local itemId = petData:valueForKey("itemId"):getCString()
        if "" ~= itemId then
            local data = {}
            data.itemId = itemId
            data.friendShip = dict:valueForKey("friendShip"):intValue()
            data.type = "dragon"
            self.m_data[#self.m_data + 1] = data
            cnt = cnt + 1
        end
    end

    local arr = ref:objectForKey("soldiers")
    if nil ~= arr then
        for i=1,arr:count() do
            local dict = arr:objectAtIndex(i - 1)
            if nil ~= dict then
                local num = dict:valueForKey("count"):intValue()
                local armyId = dict:valueForKey("armyId"):getCString()
                local data = {}
                data.count = num
                data.armyId = armyId
                data.type = "soldier"
                self.m_data[#self.m_data + 1] = data
                cnt = cnt + num
            end
        end
    end

    self:refreshView()

    self.m_armyNum:setString(CC_CMDITOA(cnt))
end

function ProtectorDetailView:refreshView(  )
    self.m_marchNode:removeAllChildren()

    local cury = 0

    local width = self.m_listNode:getContentSize().width
    for i=1,#self.m_data do
        local cell = ProtectorDetailSoldierCell.new(self.m_data[i])
        self.m_marchNode:addChild(cell)
        cell:setPositionY(cury)
        if i % 2 == 1 then
            cell:setPositionX(30)
        else
            cell:setPositionX(width * 0.5 + 30)
        end

        if i % 2 == 0 or i == #self.m_data then
            cury = cury - 97
        end
    end

    self.m_marchNode:setPosition(cc.p(0, math.abs(cury)))
    self.m_scrollView:setContentSize(cc.size(width, math.abs(cury)))
    self.m_scrollView:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - math.abs(cury)))

end

function ProtectorDetailView:onEnterFrame( ... )
    MyPrint("ProtectorDetailView:onEnterFrame")
	local cityInfo = self:getCityInfo()
	if nil == cityInfo then
		return 
	end

	local now = GlobalData:call("getTimeStamp")
    local luaData = cityInfo:call("getLuaData")
    if nil == luaData then
        return
    end
    local et = luaData:objectForKey("et"):getValue()
    MyPrint("et ", et)
	local endTime = et 

    local left = endTime - now
    left = math.floor(left)
    left = math.max(0, left)
    self.m_timeLabel:setString(format_time(left))
end








function ProtectorDetailSoldierCell:ctor( data )
    MyPrint("ProtectorDetailSoldierCell:ctor")
    dump(data, "data")
    self.data = data

    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ActivityProtectorSoldierCell.ccbi"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end
    self:addChild(node)

    local t = data.type

    if t == "soldier" then
        local armyId = data.armyId
        local armyinfo = GlobalData:call("getArmyInfoById", armyId)
        if nil == armyinfo then
            return
        end

        local name = getLang(CCCommonUtilsForLua:call("getPropById", armyId, "name"))
        self.m_nameLabel:setString(name)
        self.m_numLabel:setString(CC_CMDITOA(data.count))
        local picName = armyinfo:call("getHeadIcon")
        local star = ArmyController:call("getStarlvById", armyId)
        local pic = SoldierIconCell:call("create", picName, 88, armyId, true, star)
        if nil ~= pic then
            self.m_iconNode:addChild(pic)
        end
        local num = CCCommonUtilsForLua:call("getPropById", armyId, "level")
        local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num))
        self.m_levelNode:addChild(pic1)
    elseif t == "dragon" then
        local dragonId = data.itemId
        local baseId = CCCommonUtilsForLua:call("getPropById", dragonId, "base_id")
        local name = getLang(CCCommonUtilsForLua:call("getPropById", baseId, "name"))
        self.m_nameLabel:setString(name)
        local intimacy = data.friendShip
        local intimacyTotal = CCCommonUtilsForLua:call("getPropById", dragonId, "friendship")
        if intimacyTotal == "" then
            intimacyTotal = "0"
        end
        intimacyTotal = tonumber(intimacyTotal)
        local per = 0
        if intimacyTotal > 0 then
            per = intimacy * 100 / intimacyTotal
        end
        local perStr = tostring(per)
        perStr = perStr .. "%"
        self.m_numLabel:setString(getLang("164330", perStr))
        local levelLabel = cc.Label:create()
        local lvStr = "Lv."
        lvStr = lvStr .. CCCommonUtilsForLua:call("getPropById", dragonId, "level")
        levelLabel:setString(lvStr)
        levelLabel:setSystemFontSize(18)
        levelLabel:setColor(cc.c3b(77,37,0))
        levelLabel:setAnchorPoint(cc.p(0.5, 0.5))
        self.m_levelNode:addChild(levelLabel)

        local pic = CCCommonUtilsForLua:call("getPropById", baseId, "head_icon")
        pic = pic .. ".png"
        local spr = CCLoadSprite:call("createSprite", pic)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 88, true)
        self.m_iconNode:addChild(spr)
    elseif t == "hero" then
        local generalId = data.generalId
        local name = getLang(CCCommonUtilsForLua:call("getPropById", generalId, "name"))
        self.m_nameLabel:setString(name)
        self.m_numLabel:setString("1")
        local picName = CCCommonUtilsForLua:call("getPropById", generalId, "pic")
        picName = picName .. ".png"
        local pic = CCLoadSprite:call("createSprite", picName)
        CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 88, true)
        self.m_iconNode:addChild(pic)
        local lvStr = "Lv." .. tostring(data.level)
        local levelLabel = cc.Label:create()
        levelLabel:setString(lvStr)
        levelLabel:setSystemFontSize(18)
        levelLabel:setColor(cc.c3b(77,37,0))
        levelLabel:setAnchorPoint(cc.p(0.5, 0.5))
        self.m_levelNode:addChild(levelLabel)
    end
end






