-- 地块数据结构：
-- name        奇迹名字 默认为空
-- level       奇迹等级
-- maxdef      奇迹最大建筑值
-- curdef      奇迹当前建筑值
-- state       奇迹状态 对应KingdomMiracleManager的KingdomMiracleState
-- skin        奇迹皮肤 默认为空
-- speed       奇迹建筑值增减速度
-- updatetime  奇迹建筑值增减结束时间戳
-- owner       奇迹归属方服务器id
-- maxmarch    奇迹可集结最大上限
-- maxcontains 奇迹可容纳兵力最大上限
-- grid        奇迹地格范围
-- worldid     中立地带孵化服serverId
-- maxCharge      奇迹最大充能值
-- curCharge      奇迹当前充能值
-- chargeSpeed    奇迹充能值增减速度

local dataList = {}--军队详情
local isIpad = false
local cellWidth = 0
local cellHeight = 140
local winSize
local MIRACLE_CELL_TOUCH = "miracle_cell_touched"
local MIRACLE_GETDATA = "miracle_get_data"
local miracleNowState = 0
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
local worldId = 0
local miracleOwner = 0

-------------------------------------------- MiracleDetailCell Start --------------------------------------------
local KingdomMiracleManager = require("game.KingdomMiracle.KingdomMiracleManager")

local MiracleDetailCell = class("MiracleDetailCell", function()
    return CCTableViewCell:new()
end)

function MiracleDetailCell:create(param)
    MyPrint("MiracleDetailCell create ",param)
    --初始化界面
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/MiracleInfoDetailCell.ccbi"
    if isIpad then
        ccbiURL="hdccbi/MiracleInfoDetailCell.ccbi"
    end
    MyPrint("MiracleDetailCell ccbiURL: ",ccbiURL)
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

function MiracleDetailCell:onEnter()
end

function MiracleDetailCell:onExit()
    if self.m_updateId then
        self:getScheduler():unscheduleScriptEntry(self.m_updateId)
    end
end
function MiracleDetailCell:update( dt )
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
            local playerInfo = GlobalData:call("getPlayerInfo")
            local selfSrcServerId = playerInfo:getProperty("crossFightSrcServerId")
            if selfSrcServerId == tonumber(self.m_cellInfo.serverId) then
                local str = getLang("165276")
                str = str.."\n"..getLang("165278", format_time(updateTimeFormate))
                self.m_statusTxt:setString(str)
                self.m_statusTxt:setColor(cc.c3b(0,215,0))
            else
                local str = getLang("165277")
                str = str.."\n"..getLang("165278", format_time(updateTimeFormate))
                self.m_statusTxt:setString(str)
                self.m_statusTxt:setColor(cc.c3b(215,0,0))
            end
        else
            if self.m_updateId then
                self:getScheduler():unscheduleScriptEntry(self.m_updateId)
            end
            KingdomMiracleManager.getMiracleDetail(worldId)
        end
             
    end
end
function MiracleDetailCell:refresh(param)
    MyPrint("MiracleDetailCell refresh")
    self.m_param = param
    if self.m_openNode then
        self.m_openNode:removeAllChildren()
    end
    self.m_moveNode:setVisible(true)
    self.m_unUseNode:setVisible(false)
    self.m_renderBg:setVisible(false)
    self.m_BtnRepatriate:setVisible(false)
    self.m_statusTxt:setString("")
    if tonumber(self.m_param) == -1 then--加入行
        self.m_moveNode:setVisible(false)
        self.m_unUseNode:setVisible(true)
        self.m_tipTxt:setString(getLang("165062"))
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
    self.m_nameTxt:setString(self.m_cellInfo.name.."(#"..tostring(self.m_cellInfo.serverId)..")")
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
    local playerInfo = GlobalData:call("getPlayerInfo")
    local selfSrcServerId = playerInfo:getProperty("crossFightSrcServerId")
    if selfSrcServerId == tonumber(self.m_cellInfo.serverId) then
        self.m_statusTxt:setColor(cc.c3b(0,215,0))
    else
        self.m_statusTxt:setColor(cc.c3b(215,0,0))
    end
    MyPrint("MiracleDetailCell:refresh miracleNowState is "..tostring(miracleNowState))
    if self.m_cellInfo.arrivalTime then
        local arrivalTime = math.ceil(tonumber(self.m_cellInfo.arrivalTime) / 1000)
        local now = LuaController:call("getTimeStamp")
        if arrivalTime > now then
            self.m_updateId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1.0, false)
            self:update(0)
        else
            --进驻奇迹
            if miracleNowState == KingdomMiracleState.Fixing or miracleNowState == KingdomMiracleState.Destroying then
                if miracleOwner == tonumber(self.m_cellInfo.serverId) then
                    stateText = getLang("165044")
                else
                    stateText = getLang("165043")
                end
            elseif miracleNowState == KingdomMiracleState.Defending then
                if miracleOwner == tonumber(self.m_cellInfo.serverId) then
                    stateText = getLang("165279")
                else
                    stateText = getLang("165043")
                end
            end
            self.m_statusTxt:setString(stateText)
        end
    end
end
function MiracleDetailCell:refreshOpenCellData( )
    MyPrint("MiracleDetailCell refreshOpencell")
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
                MyPrint("KingdomMiracleTile:refreshView playerInfo is nil")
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
    MyPrint("MiracleDetailCell:refresh selfSrcServerId is ", selfSrcServerId)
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

function MiracleDetailCell:onRepatriateBtnClick()
    MyPrint("MiracleDetailCell:onRepatriateBtnClick")
    if not self.m_cellInfo then
        MyPrint("cellInfo is nil")
        return nil
    end
    KingdomMiracleManager.retreatMiracleMember(self.m_cellInfo.uuid)
    CCSafeNotificationCenter:call("postNotification", MIRACLE_REPATRIATE, CCString:create(self.m_cellInfo.uuid))
end

function MiracleDetailCell:touchCellCB( )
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
    CCSafeNotificationCenter:call("postNotification", MIRACLE_CELL_TOUCH)
end
-------------------------------------------- MiracleDetailCell End --------------------------------------------


-------------------------------------------- MiracleDetailView Begin --------------------------------------------

local MiracleDetailView = class("MiracleDetailView",
    function()
        return PopupBaseView:create()
    end
)
MiracleDetailView.__index = MiracleDetailView

function MiracleDetailView:create(cityIndex)
    local view = MiracleDetailView.new()
    if view:initView(cityIndex) == false then
        return nil
    end
    return view
end

function MiracleDetailView:initView(cityIndex)
    if self:init(true, 1) == false then
        MyPrint("MiracleDetailView init error")
        return false
    end
    MyPrint("MiracleDetailView init succese")
    if cityIndex then
        self.m_cityIndex = cityIndex
        myCityIndex = self.m_cityIndex
        MyPrint("MiracleDetailView m_cityIndex",self.m_cityIndex)
    else
        MyPrint("MiracleDetailView cityIndex is nil ")
    end

    self:setHDPanelFlag(true)
    winSize = cc.Director:getInstance():getIFWinSize()

    --loadResource
    CCLoadSprite:call("loadDynamicResourceByName", "UIComponent")
    if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
        CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
    end
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 506, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 204, true)

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/MiracleInfoDetailView.ccbi"
    isIpad = CCCommonUtilsForLua:isIosAndroidPad()
    if isIpad then
        ccbiURL="hdccbi/MiracleInfoDetailView.ccbi"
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
        MyPrint("MiracleDetailView loadccb error")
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

    if self.m_titleTxt then
        self.m_titleTxt:setString(getLang("165009"))
    end

    self.m_cityInfo = WorldController:call("getCityInfoByIndex", self.m_cityIndex)
    if not self.m_cityInfo then
        MyPrint("MiracleDetailView cityInfo is nil")
        return
    end    
    if not self.m_cityInfo:getProperty("tileServerId") then
        MyPrint("serverId is nil ")
        return
    end
    if not self.m_cityInfo:call("getLuaMap") then
        MyPrint("MiracleDetailView m_dataMap is nil")
        return
    end
    self.m_dataMap = self.m_cityInfo:call("getLuaMap")
    local tileServerId = self.m_cityInfo:getProperty("tileServerId") -- 地块所属服务器ID       
    local miracleName = self.m_dataMap.name
    if self.m_dataMap.owner and miracleName then
        if miracleName == "" then
            self.m_statLabel:setString(getLang("165009").."("..tostring(self.m_dataMap.owner)..")")
        else
            self.m_statLabel:setString(tostring(miracleName).."("..tostring(self.m_dataMap.owner)..")")
        end
    end

    self.btn_changeName:setVisible(false)
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo ~= nil then
        local owner = tileServerId
        if self.m_dataMap ~= nil and self.m_dataMap.owner ~= nil then
            owner = tonumber(self.m_dataMap.owner)
        end

        miracleOwner = owner
        local selfSrcServerId = playerInfo:getProperty("selfServerId")
        if playerInfo:getProperty("crossFightSrcServerId") ~= -1 then
            selfSrcServerId = playerInfo:getProperty("crossFightSrcServerId")
        end

        if playerInfo:getProperty("officer") == "216000" and owner == selfSrcServerId then
            self.btn_changeName:setVisible(true)
        end
    end
           
    if self.m_dataMap ~= nil and self.m_dataMap.worldid ~= nil then
        worldId = tonumber(self.m_dataMap.worldid)
    end
    if self.m_dataMap ~= nil and self.m_dataMap.state ~= nil then
        miracleNowState = tonumber(self.m_dataMap.state)
    end
   
    self.speStateSwitch = CCCommonUtilsForLua:isFunOpenByKey("neutral_final_fight")
    if self.speStateSwitch then self.m_helpBtn:setVisible(true) end

    KingdomMiracleManager.getMiracleDetail(worldId)
    return true
end

function MiracleDetailView:updateSpeState(ref)
    if ref and ref:objectForKey("speState") then
        self.speState = ref:valueForKey("speState"):boolValue()
        self:showSpeState()
    end
end

function MiracleDetailView:showSpeState()
    if self.speStateSwitch then
        if self.speState then
            self.m_speStateNode:setVisible(true)
            -- self.m_speTimeBg:setVisible(true)
            self.m_speStateLabel:setString(getLang("9200734"))

            local function runAction(sp)
                local fadeOut = cc.FadeOut:create(0.75)
                local fadeIn = cc.FadeIn:create(0.75)
                local seq = cc.Sequence:create(fadeOut, fadeIn)
                local forever = cc.RepeatForever:create(seq)
                sp:stopAllActions()
                sp:runAction(forever)
            end
            
            runAction(self.m_speTimeBg)
            runAction(self.m_speStateBg)
        else
            self.m_speTimeBg:setVisible(false)
            self.m_speStateNode:setVisible(false)
        end
    else
        self.m_speTimeBg:setVisible(false)
        self.m_speStateNode:setVisible(false)
    end
end

function MiracleDetailView:onEnter()
    local function onCellTouchedRefresh( ref )
        self:refreshTableView()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onCellTouchedRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, MIRACLE_CELL_TOUCH)

    local function onGetDataCB( ref )
        MyPrint("onGetDataCB")
        if ref == nil then
            MyPrint("MiracleDetailView getDataCB is nil")
            return
        end
        self:parseInfo(ref)
    end
    local handler2 = t:registerHandler(onGetDataCB)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, MIRACLE_GETDATA)

    local function onRepatriateRefresh( ref )
        self.m_cityInfo = WorldController:call("getCityInfoByIndex", self.m_cityIndex)
        local serverId = tonumber(self.m_cityInfo:getProperty("tileServerId"))
        MyPrint("serverId: ",serverId)
        KingdomMiracleManager.getMiracleDetail(serverId)
    end
    local handler3 = t:registerHandler(onRepatriateRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler3, MIRACLE_REPATRIATE)
    self.m_updateId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1.0, false)

    local function onRefreshName( ref )
        if ref == nil then
            return
        end

        ref = tolua.cast(ref, "CCDictionary")
        if ref == nil then
            return
        end

        local tbl = dictToLuaTable(ref)
        if tbl.nickName ~= nil and tbl.nickName ~= "" then
            local tileServerId = self.m_cityInfo:getProperty("tileServerId") -- 地块所属服务器ID       
            self.m_statLabel:setString(tostring(tbl.nickName).."("..tostring(tileServerId)..")")
        end
    end
    local handler4 = t:registerHandler(onRefreshName)
    CCSafeNotificationCenter:registerScriptObserver(self, handler4, "msg_nickname_changed")

    local function callback5(ref) self:updateSpeState(ref) end
    local handler5 = t:registerHandler(callback5)
    CCSafeNotificationCenter:registerScriptObserver(self, handler5, "MiracleDetailView:updateSpeState")  
end

function MiracleDetailView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, MIRACLE_CELL_TOUCH)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MIRACLE_GETDATA)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MIRACLE_REPATRIATE)
    CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_nickname_changed")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MiracleDetailView:updateSpeState")
    if self.m_updateId then
        self:getScheduler():unscheduleScriptEntry(self.m_updateId)
    end
end

function MiracleDetailView:initTableView()
    if self.m_tableView == nil then
        self.m_tableView = cc.TableView:create(self.m_infoList:getContentSize())
        if self.m_tableView then
            self.m_infoList:addChild(self.m_tableView)
            self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
            self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
            self.m_tableView:setDelegate()
            self.m_tableView:registerScriptHandler(MiracleDetailView.scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
            self.m_tableView:registerScriptHandler(MiracleDetailView.tableCellTouched,cc.TABLECELL_TOUCHED)
            self.m_tableView:registerScriptHandler(MiracleDetailView.cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
            self.m_tableView:registerScriptHandler(MiracleDetailView.tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
            self.m_tableView:registerScriptHandler(MiracleDetailView.numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        end 
    end   
end

function MiracleDetailView:parseInfo(ref )
    if not ref then
        MyPrint("ref is nil")
        return
    end
    local tbl = dictToLuaTable(ref)   
    -- dump(tbl, "MiracleDetailView:parseInfo tbl is: ")
    dataList = {}
    local allArmyList = tbl.army 
    local miracleNowContain = 0
    local beCopy = true

    if nil == allArmyList or allArmyList == {} then
        MyPrint("army dataList is nil")
    else
        for i,v in ipairs(allArmyList) do
            miracleNowContain = miracleNowContain + tonumber(allArmyList[i].totalTroops)
            allArmyList[i].isOpen = "0"
        end

        local superRally = CCCommonUtilsForLua:call("isFunOpenByKey", "neutral_superarmy")

        if superRally then
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local selfAllianceId = playerInfo:call("getAllianceId")
            if tbl.owner and selfAllianceId ~= tbl.owner.allianceId then
                beCopy = false
            end
        end
        if beCopy then
            dataList = allArmyList
        end
    end

    if tbl.maxSoldiers then
        miracleNowContain = math.min(miracleNowContain,tonumber(tbl.maxSoldiers))
        self.m_tipsLabel:setString(getLang("165042",miracleNowContain.."/"..tbl.maxSoldiers))
        if miracleNowContain >= tonumber(tbl.maxSoldiers) then
            canMarchInto = false
        else
            canMarchInto = true
        end
    else
        self.m_tipsLabel:setString("")
    end  

    if miracleNowState ~= KingdomMiracleState.Protecting and miracleNowState ~= KingdomMiracleState.Initing and miracleNowState ~= Creating then
        canMarchInto = false
    end

    if tbl.buf then
        self.m_buffTable = tbl.buf
        if self.m_buffTable.effectId and self.m_buffTable.value then
            local desc = CCCommonUtilsForLua:call("getPropById", self.m_buffTable.effectId, "desc")
            self.m_buffDesc = getLang(desc,self.m_buffTable.value)
            self.m_timeLabel1:setString(self.m_buffDesc)
        end        
    end
    
    if tbl.speState then
        self.speState = (tbl.speState == "1")
        self:showSpeState()
    end

    --检查军队是否可见
    local firstArmyServeId = -1
    if tbl.owner and tbl.owner.serverId then
        firstArmyServeId = tbl.owner.serverId
    end
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo == nil then
        MyPrint("KingdomMiracleTile:refreshView playerInfo is nil")
        return
    end
    local selfSrcServerId = playerInfo:getProperty("selfServerId")
    if playerInfo:getProperty("crossFightSrcServerId") ~= -1 then
        selfSrcServerId = playerInfo:getProperty("crossFightSrcServerId")
    end
    MyPrint("MiracleDetailView selfSrcServerId is ",tostring(selfSrcServerId),firstArmyServeId)
    if tonumber(selfSrcServerId) == tonumber(firstArmyServeId) then
        isCanSeeArmy = true
        self:initTableView()
        self.m_tableView:reloadData()
    else
        isCanSeeArmy = false
        canMarchInto = false
    end
end

function MiracleDetailView:update( dt )
    self.m_cityInfo = WorldController:call("getCityInfoByIndex", self.m_cityIndex)
    if not self.m_cityInfo then
        MyPrint("MiracleDetailView cityInfo is nil")
        return
    end
    self.m_dataMap = self.m_cityInfo:call("getLuaMap")
    if self.m_dataMap == nil then
        MyPrint("MiracleDetailView cityInfo is nil")
        return
    else
        if self.m_dataMap.state ~= nil then
            miracleNowState = tonumber(self.m_dataMap.state)
            if miracleNowState == KingdomMiracleState.Creating or miracleNowState == KingdomMiracleState.Initing then
                MyPrint("MiracleDetailView KingdomMiracleState is wrong")
                return
            else                
                self:setCountLabel()       
            end                     
        end
    end 
end

function MiracleDetailView:setNewFightState(state, protectTime, endProtectTime)
    -- 矿脉优化，设置争夺期的开始时间。服务器在争夺期下发一个保护截止的时间戳，客户端加保护罩
    local now = LuaController:call("getTimeStamp")
    if protectTime >0 and (state == KingdomMiracleState.Defending or state == KingdomMiracleState.Fixing or state == KingdomMiracleState.Destroying) and now < protectTime/1000 then
        state = KingdomMiracleState.Protecting
    elseif endProtectTime >0 and (state == KingdomMiracleState.Defending or state == KingdomMiracleState.Fixing or state == KingdomMiracleState.Destroying) and now >= endProtectTime/1000 then
        state = KingdomMiracleState.Protecting
    end
    return state
end

function MiracleDetailView:setCountLabel()  
    self.node_stateLabel:setVisible(false)   
    if self.m_dataMap.starttime and self.m_dataMap.updatetime and self.m_dataMap.maxdef and self.m_dataMap.curdef and self.m_dataMap.speed then
        local updateTime = tonumber(self.m_dataMap.updatetime) / 1000
        local maxDef = tonumber(self.m_dataMap.maxdef)
        local curDef = tonumber(self.m_dataMap.curdef)
        local speed = tonumber(self.m_dataMap.speed)
        local maxCharge = tonumber(self.m_dataMap.maxCharge) or 1
        local curCharge = tonumber(self.m_dataMap.curCharge) or 0
        local chargeSpeed = tonumber(self.m_dataMap.chargeSpeed) or 1
        local startTime = tonumber(self.m_dataMap.starttime) / 1000
        local now = LuaController:call("getTimeStamp")
        local updateTimeFormate = updateTime - now
        updateTimeFormate = math.max(updateTimeFormate,0)       
        local past = now - startTime
        past = math.max(past, 0)
        local total = updateTime - startTime
        total = math.max(total, 0)
        local percent = 0
        if total ~= 0 then
            percent = past / total
        end
        local chargePercent = 0
        if total ~= 0 then
            chargePercent = past / total
        end

        --特殊状态不刷新建筑值
        self.m_speTimeBg:setVisible(self.speState)
        if self.speState then percent = 0 end

        local miracleprotecttime = tonumber(self.m_dataMap.miracleprotecttime) or 0
        local miracleendprotecttime = tonumber(self.m_dataMap.miracleendprotecttime) or 0
        miracleNowState = self:setNewFightState(miracleNowState, miracleprotecttime, miracleendprotecttime)

        if miracleNowState == KingdomMiracleState.Fixing then  
            curDef = curDef + (maxDef - curDef) * percent
            curDef = math.max(curDef, 0)
            curDef = math.min(curDef, maxDef)
            self.m_troopLabel1:setString(getLang("165044"))        
            self.node_stateLabel:setVisible(true)            
        elseif miracleNowState == KingdomMiracleState.Destroying then             
            curDef  = curDef * (1 - percent)
            curDef = math.max(curDef, 0)
            curDef = math.min(curDef, maxDef)
            self.m_troopLabel1:setString(getLang("165043"))        
            self.node_stateLabel:setVisible(true)       
        elseif miracleNowState == KingdomMiracleState.Protecting then
            self.m_troopLabel1:setString(getLang("165081"))        
            self.node_stateLabel:setVisible(true) 
        elseif miracleNowState == KingdomMiracleState.Defending then
            self.node_stateLabel:setVisible(false)
        end 
        if updateTimeFormate > 0 then
            self.m_troopLabel2:setString(format_time(updateTimeFormate)) 
        end   
        curDef = math.max(curDef, 0)
        self.m_defLabel1:setString(getLang("165040"))
        self.m_defLabel2:setString(string.format("%d/%d",curDef,maxDef))        
        if CCCommonUtilsForLua:isFunOpenByKey('neutral_defend_charge') 
        and (miracleNowState == KingdomMiracleState.Defending 
        or miracleNowState == KingdomMiracleState.Destroying 
        or miracleNowState == KingdomMiracleState.Fixing)then
            self.node_stateLabel:setVisible(true)
            if miracleNowState == KingdomMiracleState.Defending then
                curCharge = curCharge + (maxCharge - curCharge) * chargePercent
            end
            curCharge = math.max(curCharge, 0)
            curCharge = math.min(curCharge, maxCharge)
            self.m_helpBtn1:setVisible(true)
            self.m_troopLabel1:setString(getLang("9201166"))    
            self.m_defLabel3:setVisible(true)   
            self.m_defLabel4:setVisible(true)  
            self.m_defLabel3:setString(getLang("9201164"))
            self.m_defLabel4:setString(string.format("%d/%d",curCharge,maxCharge))
        end  
    end    
end

function MiracleDetailView:onTouchBegan(x, y)
    return true
end

function MiracleDetailView:onTouchMoved(x, y)
end

function MiracleDetailView:onTouchEnded(x, y)
end

function MiracleDetailView:onTipBtnClick()
    LuaController:call("showFAQ","45252")
end

function MiracleDetailView:onClickHelp()
    if self.m_dataMap and self.m_dataMap.worldid then
        local view = Drequire("game.KingdomMiracle.OtherDetailView"):create(self.m_dataMap.worldid)
        PopupViewController:addPopupView(view)
    end
end

function MiracleDetailView:onClickHelp1()
    local params = {}
    params.title = getLang("102271")
    params.info = getLang("9201165") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function MiracleDetailView.scrollViewDidScroll(view)

end

function MiracleDetailView.tableCellTouched(tab,cell)
    if cell then
        cell:touchCellCB()
    end
end

function MiracleDetailView.cellSizeForTable(tab,idx)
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

function MiracleDetailView.tableCellAtIndex(tab, idx)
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
            local miracleCell = MiracleDetailCell.new()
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
        local miracleCell = MiracleDetailCell.new()
        cell = miracleCell:create(idIndex)
    else
        cell:refresh(idIndex)
    end
    return cell    
end

function MiracleDetailView:numberOfCellsInTableView(tab)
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

function MiracleDetailView:refreshTableView( )
    local curr = self.m_tableView:getContentOffset()
    local max = self.m_tableView:maxContainerOffset()
    local min = self.m_tableView:minContainerOffset()
    self.m_tableView:reloadData()
    curr.y = curr.y + self.m_tableView:minContainerOffset().y - min.y
    self.m_tableView:setContentOffset(curr)
end

function MiracleDetailView:onClickChangeName( )
    local name = ""
    if self.m_dataMap ~= nil and self.m_dataMap.name ~= nil then
        name = self.m_dataMap.name
    end
    if self.m_dataMap ~= nil and self.m_dataMap.worldid ~= nil then
        worldId = self.m_dataMap.worldid
    end

    require("game.CommonPopup.CommonChangeNameView")
    local dict = {}
    dict.changeType = 2
    dict.target = tonumber(worldId)
    dict.targetNowName = name
    local view = CommonChangeNameView:create(dict)
    PopupViewController:call("addPopupView", view)
end

return MiracleDetailView

