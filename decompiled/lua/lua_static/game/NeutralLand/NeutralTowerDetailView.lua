-- 地块数据结构：
-- owner       哨塔归属方服务器id
-- allianceid  哨塔归属方联盟id
-- grid        哨塔占地格数
-- itemid      哨塔配置表id
-- point       哨塔index
-- uuid        哨塔uuid
-- worldid     中立地带最初归属

local dataList = {}--军队详情
local isIpad = false
local cellWidth = 0
local cellHeight = 140
local winSize
local NEUTRALTOWER_CELL_TOUCH = "neutraltower_cell_touched"
local NEUTRALTOWER_GETDATA = "neutraltower_get_data"
local smallCellHeight = 120
local isCanSeeArmy = false --奇迹被别人占领时不可见，否则（被自己占领或者无人占领）可以看见
local smallCellOpenHeight = 0
local cellFontSize = 22
local cellFontSizeSmall = 18
local cellFontXRight = 150
local cellFontXLeft = 80
local cellFontYHigh = 100
local cellFontYLow = 40
local myCityIndex = 0
local canMarchInto = false
local MIRACLE_REPATRIATE = "MIRACLE_repatriate"
local KingdomMiracleManager = require("game.KingdomMiracle.KingdomMiracleManager")
-------------------------------------------- NeutralTowerDetailCell Start --------------------------------------------
local NeutralTowerDetailCell = class("NeutralTowerDetailCell", function()
    return CCTableViewCell:new()
end)

function NeutralTowerDetailCell:create(param)
    MyPrint("NeutralTowerDetailCell create ",param)
    --初始化界面
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/MiracleInfoDetailCell.ccbi"
    if isIpad then
        ccbiURL="hdccbi/MiracleInfoDetailCell.ccbi"
    end
    MyPrint("NeutralTowerDetailCell ccbiURL: ",ccbiURL)
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("MiracleInfoDetailCell loadccb error")
        return false
    end
    self:addChild(nodeccb)
    self.ccbNode = nodeccb

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)

    self:setContentSize(nodeccb:getContentSize())
    self.m_isOpen = false
    self.m_param = param
    self.m_openNode = cc.Node:create()
    self:addChild(self.m_openNode)
    self:refresh(param)
    return self
end

function NeutralTowerDetailCell:onEnter()
end

function NeutralTowerDetailCell:onExit()
    if self.m_updateId then
        self:getScheduler():unscheduleScriptEntry(self.m_updateId)
    end
end
function NeutralTowerDetailCell:update( dt )
    if tonumber(self.m_param) == -1 then
        return
    end

    if not self.m_cellInfo then
        MyPrint("cellInfo is nil")
        return nil
    end
    if self.m_cellInfo.arrivalTime then
        local arrivalTime = math.ceil(tonumber(self.m_cellInfo.arrivalTime) / 1000)
        local now = LuaController:call("getTimeStamp")
        local updateTimeFormate = arrivalTime - now
        updateTimeFormate = math.max(updateTimeFormate,0)
        if updateTimeFormate > 0 then 
            self.m_statusTxt:setString(getLang("115131",format_time(updateTimeFormate)))
            self.m_statusTxt:setVisible(true)
        else
            if self.m_updateId then
                self:getScheduler():unscheduleScriptEntry(self.m_updateId)
            end
        end
             
    end
end
function NeutralTowerDetailCell:refresh(param)
    MyPrint("NeutralTowerDetailCell refresh")
    self.m_param = param
    if self.m_openNode then
        self.m_openNode:removeAllChildren()
    end
    self.m_moveNode:setVisible(true)
    self.m_unUseNode:setVisible(false)
    self.m_renderBg:setVisible(false)
    self.m_BtnRepatriate:setVisible(false)
    self.m_statusTxt:setString("")
    self.m_statusTxt:setVisible(false)
    if tonumber(self.m_param) == -1 then--加入行
        self.m_moveNode:setVisible(false)
        self.m_unUseNode:setVisible(true)
        self.m_tipTxt:setString(getLang("165214"))
        return self
    end
    self.m_cellInfo = dataList[param]
    if not self.m_cellInfo then
        MyPrint("cellInfo is nil")
        return nil
    end

    local pic = self.m_cellInfo.pic
    if pic == "" or pic == "0" then
        pic = "g044"
    end
    pic = pic..".png"
    local spr = CCLoadSprite:call("createSprite", pic, 9)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100, true)
    self.m_icon:removeAllChildren()
    self.m_icon:addChild(spr)
    local picVer = tonumber(self.m_cellInfo.picVer)
    local uid = self.m_cellInfo.uid
    if CCCommonUtilsForLua:call("isUseCustomPic", tonumber(picVer)) then
        local headImgNode = HFHeadImgNode:call("create")
        if headImgNode ~= nil then
            headImgNode:call("initHeadImgUrl2", self.m_icon, CCCommonUtilsForLua:call("getCustomPicUrl", uid, tonumber(picVer)), 1.0, 100, true)
        end
    end

    local armyNum = tonumber(self.m_cellInfo.totalTroops)
    self.m_nameTxt:setString(self.m_cellInfo.name)
    self.m_armyNum:setString(getLang("108557")..":"..armyNum)

    --是否打开、关闭状态
    self.ccbNode:setPositionY(0)
    if dataList[self.m_param].isOpen == "0" then
        self.m_isOpen = false
        self.m_arrow:setRotation(-180)
    else
        self.m_isOpen = true
        self.m_arrow:setRotation(-90)
        self:refreshOpenCellData()
    end

    if self.m_updateId then
        self:getScheduler():unscheduleScriptEntry(self.m_updateId)
    end
    self.m_statusTxt:setVisible(false)
    if self.m_cellInfo.arrivalTime then
        local arrivalTime = math.ceil(tonumber(self.m_cellInfo.arrivalTime) / 1000)
        local now = LuaController:call("getTimeStamp")
        if arrivalTime > now then
            self.m_updateId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1.0, false)
            self:update(0)
        end
    end
end
function NeutralTowerDetailCell:refreshOpenCellData( )
    MyPrint("NeutralTowerDetailCell refreshOpencell")
    self.m_renderBg:setVisible(self.m_isOpen)
    self.m_renderBg:removeAllChildren()
    local openCellNum = 0
    if self.m_openNode then
        self.m_openNode:removeAllChildren()
    end
    self.m_soldiers = self.m_cellInfo.soldiers
    self.m_genarals = self.m_cellInfo.newGeneral
    self.m_dragon = self.m_cellInfo.petDragon

    if self.m_dragon then
        dump(self.m_dragon,"NeutralTowerDetailCell dragon: ")
        local node_dragon = cc.Node:create()
        self.m_openNode:addChild(node_dragon)
        local itemId = self.m_dragon.itemId
        local friendShip = self.m_dragon.friendShip
        if itemId and friendShip then
            friendShip = tonumber(friendShip)
            local baseId = CCCommonUtilsForLua:call("getPropById", itemId, "base_id")
            --name
            local name = getLang(CCCommonUtilsForLua:call("getPropById", baseId, "name"))
            local labelName = cc.Label:createWithSystemFont(name, "Helvetica", cellFontSize)
            node_dragon:addChild(labelName)
            labelName:setColor(cc.c3b(116, 64, 0))
            labelName:setAnchorPoint(cc.p(0,0.5))
            labelName:setPosition(cc.p(cellFontXRight,cellFontYHigh))
            --friendship
            local friendShipTotal = CCCommonUtilsForLua:call("getPropById", itemId, "friendship")
            MyPrint("friendShipTotal ",friendShipTotal)
            local per = math.floor(friendShip * 100 / friendShipTotal) 
            per = per.."%"
            per = getLang("164330",per)
            local labelFriendShip = cc.Label:createWithSystemFont(per, "Helvetica", cellFontSize)
            node_dragon:addChild(labelFriendShip)
            labelFriendShip:setColor(cc.c3b(116, 64, 0))
            labelFriendShip:setAnchorPoint(cc.p(0,0.5))
            labelFriendShip:setPosition(cc.p(cellFontXRight,cellFontYLow))
            --pic
            local pic = CCCommonUtilsForLua:call("getPropById", baseId, "head_icon")..".png"
            local iconSpr = CCLoadSprite:createSprite(pic)
            if iconSpr then
                local iconMaxSize = 90
                if isIpad then
                    iconMaxSize = 180
                end
                CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, iconMaxSize, true)
                node_dragon:addChild(iconSpr)
                iconSpr:setPosition(cc.p(cellFontXLeft,(cellFontYLow + cellFontYHigh) / 2))
            end
            --level
            local level = "Lv."..CCCommonUtilsForLua:call("getPropById", itemId, "level")
            local labelLevel = cc.Label:createWithSystemFont(level, "Helvetica", cellFontSizeSmall)
            node_dragon:addChild(labelLevel)
            labelLevel:setColor(cc.c3b(116, 64, 0))
            labelLevel:setPosition(cc.p(cellFontXLeft,cellFontYLow))
        end        
        openCellNum = openCellNum +1
        if openCellNum % 2 == 0 then
            node_dragon:setPositionX(winSize.width / 2)
        end
        node_dragon:setPositionY(-math.ceil(openCellNum / 2) * smallCellHeight) 
    end

    if self.m_genarals then
        dump(self.m_genarals,"NeutralTowerDetailCell generals: ")
        local node_general = cc.Node:create()
        self.m_openNode:addChild(node_general)
        local geneId = self.m_genarals.generalId
        local level = self.m_genarals.level

        local pic = CCCommonUtilsForLua:call("getPropById", geneId, "pic")..".png"
        MyPrint("pic ",pic)
        local cf = CCLoadSprite:call("getSF",pic)
        if cf == nil then
            pic = "hero_head_1.png"
        end
        local iconSpr = CCLoadSprite:createSprite(pic)
        if iconSpr then
            local iconMaxSize = 90
            if isIpad then
                iconMaxSize = 180
            end
            CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, iconMaxSize, true)
            node_general:addChild(iconSpr)
            iconSpr:setPosition(cc.p(cellFontXLeft,(cellFontYLow + cellFontYHigh) / 2 ))
        end
        if geneId then
            local title = getLang(CCCommonUtilsForLua:call("getPropById", geneId, "title"))
            local name = getLang(CCCommonUtilsForLua:call("getPropById", geneId, "name"))
            local labelTitle = cc.Label:createWithSystemFont(title, "Helvetica", cellFontSize)
            node_general:addChild(labelTitle)
            labelTitle:setAnchorPoint(cc.p(0,0.5))
            labelTitle:setColor(cc.c3b(116, 64, 0))
            labelTitle:setPosition(cc.p(cellFontXRight,cellFontYHigh))
            local labelName = cc.Label:createWithSystemFont(name, "Helvetica", cellFontSize)
            node_general:addChild(labelName)
            labelName:setAnchorPoint(cc.p(0,0.5))
            labelName:setColor(cc.c3b(116, 64, 0))
            labelName:setPosition(cc.p(cellFontXRight,cellFontYLow))
        end        
        if level then
            level = "Lv."..level
            local labelLevel = cc.Label:createWithSystemFont(level, "Helvetica", cellFontSizeSmall)
            node_general:addChild(labelLevel)
            labelLevel:setColor(cc.c3b(116, 64, 0))
            labelLevel:setPosition(cc.p(cellFontXLeft,cellFontYLow))
        end                
        openCellNum = openCellNum + 1
        if openCellNum % 2 == 0 then
            node_general:setPositionX(winSize.width / 2)
        end
        node_general:setPositionY(-math.ceil(openCellNum / 2) * smallCellHeight) 
    end

    if self.m_soldiers then
        dump(self.m_soldiers,"NeutralTowerDetailCell m_soldiers: ")
        for i,v in ipairs(self.m_soldiers) do
            local node_soldier = cc.Node:create()
            self.m_openNode:addChild(node_soldier)
            local armyId = self.m_soldiers[i].armyId
            local count = self.m_soldiers[i].count
            local star = self.m_soldiers[i].star

            --name
            local name = CCCommonUtilsForLua:call("getNameById", armyId)
            local labelName = cc.Label:createWithSystemFont(name, "Helvetica", cellFontSize)
            node_soldier:addChild(labelName)
            labelName:setAnchorPoint(cc.p(0,0.5))
            labelName:setColor(cc.c3b(116, 64, 0))
            labelName:setPosition(cc.p(cellFontXRight,cellFontYHigh))        

            --icon
            local armyIcon = ArmyController:call("getArmyIconById", armyId)
            local iconSpr = CCLoadSprite:createSprite(armyIcon)
            if iconSpr then
                local iconMaxSize = 120
                if isIpad then
                    iconMaxSize = 220
                end
                CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, iconMaxSize, true)
                node_soldier:addChild(iconSpr)
                iconSpr:setPosition(cc.p(cellFontXLeft,(cellFontYLow + cellFontYHigh) / 2 - 10))
            end

            --count
            count = CC_CMDITOA(count)
            local labelCount = cc.Label:createWithSystemFont(count, "Helvetica", cellFontSize)
            node_soldier:addChild(labelCount)
            labelCount:setAnchorPoint(cc.p(0,0.5))
            labelCount:setColor(cc.c3b(116, 64, 0))
            labelCount:setPosition(cc.p(cellFontXRight,cellFontYLow))     

            --sodierRoman
            armyId = tostring(armyId)
            local num1 = CCCommonUtilsForLua:call("getPropById", armyId, "level")
            local romanSpr = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))
            if romanSpr then
                local iconMaxSize = 40
                if isIpad then
                    iconMaxSize = 80
                end
                CCCommonUtilsForLua:call("setSpriteMaxSize", romanSpr, iconMaxSize, true)
                node_soldier:addChild(romanSpr)
                romanSpr:setPosition(cc.p(cellFontXLeft,cellFontYLow))
            end

            --star
            local playerInfo = GlobalData:call("getPlayerInfo")
            if playerInfo == nil then
                return
            end
            if playerInfo:getProperty("name") == self.m_cellInfo.name then
                star = ArmyController:call("getInstance"):call("getStarlvById",armyId)
                MyPrint("armystar: ",star)
            end
            if tonumber(star) >= 1 then
                local starBg = CCLoadSprite:createSprite("soldier_star_lv.png")
                if starBg then
                    local iconMaxSize = 30
                    if isIpad then
                        iconMaxSize = 60
                    end
                    CCCommonUtilsForLua:call("setSpriteMaxSize", starBg, iconMaxSize, true)
                    node_soldier:addChild(starBg)
                    starBg:setPosition(cc.p((cellFontXLeft + cellFontXRight) / 2,cellFontYHigh + 20))
                end   
                local starLabel = cc.LabelBMFont:create(star, "pve_fnt_boss.fnt")
                starLabel:setScale(0.3)
                if isIpad then
                    starLabel:setScale(0.5)
                end
                starLabel:setPosition(starBg:getPosition())
                node_soldier:addChild(starLabel)
            end        
            openCellNum = openCellNum + 1
            if openCellNum % 2 == 0 then
                node_soldier:setPositionX(winSize.width / 2)
            end
            node_soldier:setPositionY(-math.ceil(openCellNum / 2) * smallCellHeight) 
        end
    end

    smallCellOpenHeight = math.ceil(openCellNum / 2) * smallCellHeight

    local officer = 0
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo and playerInfo:getProperty("officer") ~= "" then
        officer = tonumber(playerInfo:getProperty("officer"))
    end
    local selfSrcServerId = playerInfo:getProperty("selfServerId")
    if playerInfo:getProperty("crossFightSrcServerId") ~= -1 then
        selfSrcServerId = playerInfo:getProperty("crossFightSrcServerId")
    end
    MyPrint("NeutralTowerDetailCell:refresh selfSrcServerId is ", selfSrcServerId)
    if officer == 216000 and self.m_cellInfo.uid ~= playerInfo:getProperty("uid") and tonumber(self.m_cellInfo.serverId) == selfSrcServerId then
        local btnAddHt = 0
        if isIpad then
            smallCellOpenHeight = smallCellOpenHeight + 160
            btnAddHt = 160
        else
            smallCellOpenHeight = smallCellOpenHeight + 80
            btnAddHt = 80
        end
        CCCommonUtilsForLua:setButtonTitle(self.m_BtnRepatriate, getLang("115157"))
        self.m_BtnRepatriate:setVisible(true)
        self.m_BtnRepatriate:retain()
        self.m_BtnRepatriate:removeFromParent()
        self.m_openNode:addChild(self.m_BtnRepatriate)
        self.m_BtnRepatriate:setPosition(cc.p(cellWidth / 2, -smallCellOpenHeight + btnAddHt / 2))
        self.m_BtnRepatriate:release()
    end
    self.m_renderBg:setContentSize(cc.size(self.m_renderBg:getContentSize().width,smallCellOpenHeight))
    self.m_openNode:setPositionY(smallCellOpenHeight)
    self.ccbNode:setPositionY(self.ccbNode:getPositionY() + smallCellOpenHeight)
end

function NeutralTowerDetailCell:onRepatriateBtnClick()
    MyPrint("NeutralTowerDetailCell:onRepatriateBtnClick")
    if not self.m_cellInfo then
        MyPrint("cellInfo is nil")
        return nil
    end
    KingdomMiracleManager.retreatMiracleMember(self.m_cellInfo.uuid)
    CCSafeNotificationCenter:call("postNotification", MIRACLE_REPATRIATE, CCString:create(self.m_cellInfo.uuid))
end

function NeutralTowerDetailCell:touchCellCB( )
    if tonumber(self.m_param) == -1 then
        WorldController:call("openMarchDeploy", myCityIndex, 0)
        return
    end
    self.m_isOpen = not self.m_isOpen
    for i,v in ipairs(dataList) do
        dataList[i].isOpen = "0"
    end
    self.ccbNode:setPositionY(0)
    local openCellNum = 0
    if self.m_isOpen then
        dataList[self.m_param].isOpen = "1"
        if dataList[self.m_param].newGeneral then
            openCellNum = openCellNum + 1
        end
        if dataList[self.m_param].petDragon then
            openCellNum = openCellNum + 1
        end
        if dataList[self.m_param].soldiers then
            openCellNum = openCellNum + #dataList[self.m_param].soldiers
        end
        MyPrint("openCellNum: ",openCellNum)
    end
    smallCellOpenHeight = math.ceil(openCellNum / 2) * smallCellHeight
    local officer = 0
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo and playerInfo:getProperty("officer") ~= "" then
        officer = tonumber(playerInfo:getProperty("officer"))
    end
    local selfSrcServerId = playerInfo:getProperty("selfServerId")
    if playerInfo:getProperty("crossFightSrcServerId") ~= -1 then
        selfSrcServerId = playerInfo:getProperty("crossFightSrcServerId")
    end
    if officer == 216000 and self.m_cellInfo.uid ~= playerInfo:getProperty("uid") and tonumber(self.m_cellInfo.serverId) == selfSrcServerId then
        if isIpad then
            smallCellOpenHeight = smallCellOpenHeight + 160
        else
            smallCellOpenHeight = smallCellOpenHeight + 80
        end
    end
    self.m_renderBg:setVisible(self.m_isOpen)
    CCSafeNotificationCenter:call("postNotification", NEUTRALTOWER_CELL_TOUCH)
end
-------------------------------------------- NeutralTowerDetailCell End --------------------------------------------


-------------------------------------------- NeutralTowerDetailView Begin --------------------------------------------

local NeutralTowerDetailView = class("NeutralTowerDetailView",
    function()
        return PopupBaseView:create()
    end
)
NeutralTowerDetailView.__index = NeutralTowerDetailView

function NeutralTowerDetailView:create(cityIndex)
    local view = NeutralTowerDetailView.new()
    if view:initView(cityIndex) == false then
        return nil
    end
    return view
end

function NeutralTowerDetailView:initView(cityIndex)
    if self:init(true, 1) == false then
        MyPrint("NeutralTowerDetailView init error")
        return false
    end
    MyPrint("NeutralTowerDetailView init succese")
    if cityIndex then
        self.m_cityIndex = cityIndex
        myCityIndex = self.m_cityIndex
        MyPrint("NeutralTowerDetailView m_cityIndex",self.m_cityIndex)
    else
        MyPrint("NeutralTowerDetailView cityIndex is nil ")
    end

    self:setHDPanelFlag(true)
    winSize = cc.Director:getInstance():getIFWinSize()

    --loadResource
    CCLoadSprite:call("loadDynamicResourceByName", "UIComponent")
    CCLoadSprite:call("loadDynamicResourceByName", "newHero")
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 506, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 204, true)

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/NeutralTowerDetailView.ccbi"
    isIpad = CCCommonUtilsForLua:isIosAndroidPad()
    if isIpad then
        ccbiURL="hdccbi/NeutralTowerDetailView.ccbi"
        cellFontSize = 48
        cellFontSizeSmall = 32
        cellFontXRight = 280
        cellFontXLeft = 126
        cellFontYHigh = 156
        cellFontYLow = 43
        cellHeight = 270
        smallCellHeight = 220
    end

    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("NeutralTowerDetailView loadccb error")
        return false
    end
    
    local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    layer:setContentSize(winSize)
    self:addChild(layer)

    self:addChild(nodeccb)
    self.ccbNode = nodeccb

    if isIpad then
        self:setContentSize(winSize)
    else
        self:setContentSize(nodeccb:getContentSize())
    end
    
    local addHeight = self:call("getExtendHeight")
    self.m_infoList:setPositionY(self.m_infoList:getPositionY() - addHeight)
    self.m_infoList:setContentSize(self.m_infoList:getContentSize().width,self.m_infoList:getContentSize().height + addHeight)
    layer:setPositionY(-addHeight)
    cellWidth = self.m_infoList:getContentSize().width

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:registerScriptTouchHandler(onTouch)
    end

    self.m_cityInfo = WorldController:call("getCityInfoByIndex", self.m_cityIndex)
    if not self.m_cityInfo then
        MyPrint("NeutralTowerDetailView cityInfo is nil")
        return false
    end    
    if not self.m_cityInfo:getProperty("tileServerId") then
        MyPrint("serverId is nil ")
        return false
    end
    if not self.m_cityInfo:call("getLuaMap") then
        MyPrint("NeutralTowerDetailView m_dataMap is nil")
        return false
    end
    self.m_dataMap = self.m_cityInfo:call("getLuaMap")
    local itemId = ""
    if self.m_dataMap.itemid ~= nil then
        itemId = self.m_dataMap.itemid
    end
    if self.m_dataMap.owner then
        self.m_statLabel:setString(CCCommonUtilsForLua:call("getNameById", itemId).."("..tostring(self.m_dataMap.owner)..")")
    else
        self.m_statLabel:setString(CCCommonUtilsForLua:call("getNameById", itemId))
    end
    self.m_titleTxt:setString(CCCommonUtilsForLua:call("getNameById", itemId))
           
    local worldId = -1
    local towerUuid = ""
    if self.m_dataMap.worldid ~= nil then
        worldId = self.m_dataMap.worldid
    end
    if self.m_dataMap.uuid ~= nil then
        towerUuid = self.m_dataMap.uuid
    end

    NeutralLandManager.getTowerDetail(worldId, towerUuid)
    return true
end

function NeutralTowerDetailView:onEnter()
    local function onCellTouchedRefresh( ref )
        self:refreshTableView()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onCellTouchedRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, NEUTRALTOWER_CELL_TOUCH)

    local function onGetDataCB( ref )
        MyPrint("onGetDataCB")
        if ref == nil then
            MyPrint("NeutralTowerDetailView getDataCB is nil")
            return
        end
        self:parseInfo(ref)
    end
    local handler2 = t:registerHandler(onGetDataCB)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, NEUTRALTOWER_GETDATA)

    local function onRepatriateRefresh( ref )
        self.m_cityInfo = WorldController:call("getCityInfoByIndex", self.m_cityIndex)
        if not self.m_cityInfo:call("getLuaMap") then
            MyPrint("NeutralTowerDetailView m_dataMap is nil")
            return
        end

        self.m_dataMap = self.m_cityInfo:call("getLuaMap")
        local worldId = -1
        local towerUuid = ""
        if self.m_dataMap.worldid ~= nil then
            worldId = self.m_dataMap.worldid
        end
        if self.m_dataMap.uuid ~= nil then
            towerUuid = self.m_dataMap.uuid
        end
        NeutralLandManager.getTowerDetail(worldId, towerUuid)
    end
    local handler3 = t:registerHandler(onRepatriateRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler3, MIRACLE_REPATRIATE)
end

function NeutralTowerDetailView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, NEUTRALTOWER_CELL_TOUCH)
    CCSafeNotificationCenter:unregisterScriptObserver(self, NEUTRALTOWER_GETDATA)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MIRACLE_REPATRIATE)
end

function NeutralTowerDetailView:initTableView()
    if self.m_tableView == nil then
        self.m_tableView = cc.TableView:create(self.m_infoList:getContentSize())
        if self.m_tableView then
            self.m_infoList:addChild(self.m_tableView)
            self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
            self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
            self.m_tableView:setDelegate()
            self.m_tableView:registerScriptHandler(NeutralTowerDetailView.scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
            self.m_tableView:registerScriptHandler(NeutralTowerDetailView.tableCellTouched,cc.TABLECELL_TOUCHED)
            self.m_tableView:registerScriptHandler(NeutralTowerDetailView.cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
            self.m_tableView:registerScriptHandler(NeutralTowerDetailView.tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
            self.m_tableView:registerScriptHandler(NeutralTowerDetailView.numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        end 
    end   
end

function NeutralTowerDetailView:parseInfo(ref )
    if not ref then
        MyPrint("ref is nil")
        return
    end
    local tbl = dictToLuaTable(ref)   
    dump(tbl,"NeutralTowerDetailView tbl")
    dataList = tbl.army
    local miracleNowContain = 0
    local hasArmy = false
    local isNpcInside = false
    local configId = self.m_dataMap.itemid
    if self.m_dataMap ~= nil and self.m_dataMap.configId ~= "" then
        isNpcInside = true
    end

    if nil == dataList then
        MyPrint("army dataList is nil")
        dataList = {}
    end

    if isNpcInside and tbl.soldiers then
        local npcData = {}
        npcData.soldiers = tbl.soldiers
        npcData.name = CCCommonUtilsForLua:call("getNameById", configId)
        npcData.pic = CCCommonUtilsForLua:call("getPropById", configId, "icon")
        local totalTroops = 0
        for i=1,#tbl.soldiers do
            totalTroops = totalTroops + tonumber(tbl.soldiers[i].count)
        end
        npcData.totalTroops = totalTroops
        dataList = {}
        dataList[1] = npcData
    end

    for i,v in ipairs(dataList) do
        dataList[i].isOpen = "0"
        miracleNowContain = miracleNowContain + tonumber(dataList[i].totalTroops)
    end
    dump(dataList,"NeutralTowerDetailView dataList: ")

    if tbl.maxSoldiers then
        miracleNowContain = math.min(miracleNowContain,tonumber(tbl.maxSoldiers))
        if miracleNowContain >= tonumber(tbl.maxSoldiers) then
            canMarchInto = false
        else
            canMarchInto = true
        end
    end  
    self.m_tipsLabel:setString(getLang("165214"))

    local descDialog = CCCommonUtilsForLua:call("getPropById", configId, "base_desc")
    local descNum = CCCommonUtilsForLua:call("getPropById", configId, "base_num")
    local descTbl = string.split(descNum, ";")
    local hyperText = "<s 20><c ffffffff>"..getLangWithTable(descDialog, descTbl)
    local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(400,0),true)
    dateLabel:setAnchorPoint(cc.p(0.5,0.5))
    self.m_buffNode:removeAllChildren()
    self.m_buffNode:addChild(dateLabel)
    
    --检查军队是否可见
    local firstArmyAllianceId = "1"
    if tbl.owner and tbl.owner.allianceId then
        firstArmyAllianceId = tbl.owner.allianceId
    end
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo == nil then
        return
    end
    local selfAllianceId = playerInfo:call("getAllianceId")
    MyPrint("NeutralTowerDetailView selfAllianceId is ",tostring(selfAllianceId),tostring(firstArmyAllianceId))
    if tostring(selfAllianceId) == tostring(firstArmyAllianceId) or isNpcInside then
        isCanSeeArmy = true
        self:initTableView()
        self.m_tableView:reloadData()
    else
        isCanSeeArmy = false
        canMarchInto = false
    end
end

function NeutralTowerDetailView:onTouchBegan(x, y)
    return true
end

function NeutralTowerDetailView:onTouchMoved(x, y)
end

function NeutralTowerDetailView:onTouchEnded(x, y)
end

function NeutralTowerDetailView:onTipBtnClick()
    -- LuaController:call("showFAQ","45252")
end

function NeutralTowerDetailView.scrollViewDidScroll(view)

end

function NeutralTowerDetailView.tableCellTouched(tab,cell)
    if cell then
        cell:touchCellCB()
    end
end

function NeutralTowerDetailView.cellSizeForTable(tab,idx)
    if isCanSeeArmy == false then
        return 0,0
    end
    local idIndex = idx + 1
    if canMarchInto and idIndex == #dataList + 1 then
        return cellWidth,cellHeight
    end
    if idIndex > #dataList then
        return 0,0
    end
    local nowcellHeight = cellHeight
    if (dataList[idIndex].isOpen == "1") then
        nowcellHeight = nowcellHeight + smallCellOpenHeight
    end
    return cellWidth,nowcellHeight    
end

function NeutralTowerDetailView.tableCellAtIndex(tab, idx)
    if isCanSeeArmy == false then
        return nil
    end
    local idIndex = idx + 1    
    if canMarchInto and idIndex == #dataList + 1 then--最末行添加“+”
        if idIndex > #dataList + 1 then
            return nil
        end
        local cell = tab:dequeueCell()
        if not cell then
            local miracleCell = NeutralTowerDetailCell.new()
            cell = miracleCell:create(-1)
        else
            cell:refresh(-1)
        end
        return cell   
    end

    if idIndex > #dataList then
        return nil
    end
    local cell = tab:dequeueCell()
    if not cell then
        local miracleCell = NeutralTowerDetailCell.new()
        cell = miracleCell:create(idIndex)
    else
        cell:refresh(idIndex)
    end
    return cell    
end

function NeutralTowerDetailView:numberOfCellsInTableView(tab)
    if isCanSeeArmy == false then
        return 0 
    else
        if canMarchInto then
            return table.getn(dataList) + 1 --最末行添加“+”
        else        
            return table.getn(dataList)
        end
    end
end

function NeutralTowerDetailView:refreshTableView( )
    local curr = self.m_tableView:getContentOffset()
    local max = self.m_tableView:maxContainerOffset()
    local min = self.m_tableView:minContainerOffset()
    self.m_tableView:reloadData()
    curr.y = curr.y + self.m_tableView:minContainerOffset().y - min.y
    self.m_tableView:setContentOffset(curr)
end

return NeutralTowerDetailView

