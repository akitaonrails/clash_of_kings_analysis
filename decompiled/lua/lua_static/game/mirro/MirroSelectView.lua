local MirroSelectManager = require("game.mirro.MirroSelectManager")

MirroSelectView = class("MirroSelectView", function()
        return PopupBaseView:create()
    end
)
MirroSelectView.__index = MirroSelectView

local circleRadius = 70
local PI = 3.1415926
local circleMoveAngle = 36 * PI / 180
local mainCityLv = FunBuildController:call("getMainCityLv")

local mirroMaxUseTime = MirroSelectManager.mirroMaxUseTime
local mirroFindCount = MirroSelectManager.mirroFindCount 
local mirroUnlockLevelWood = MirroSelectManager.woodUnlockLevel
local mirroUnlockLevelFood = MirroSelectManager.foodUnlockLevel
local mirroUnlockLevelIron = MirroSelectManager.ironUnlockLevel
local mirroUnlockLevelStone = MirroSelectManager.stoneUnlockLevel

local MirroSelect_Cell_Height = 70
local MirroSelect_Cell_Width = 500
local MainContentArea_Height = 360
------------------------------------------ MirroSelectCell Start --------------------------------------------
local MirroSelectCell = class("MirroSelectCell", function()
    return cc.Layer:create()
end)

function MirroSelectCell:create(searchType, clickArea)
    local ret = MirroSelectCell.new()
    if ret:init(searchType, clickArea) == false then
        return nil
    end
    return ret
end

function MirroSelectCell:init(searchType, clickArea)
    local ccbiURL = ""
    ccbiURL = "ccbi/MagicMirrorCell.ccbi"
    local  proxy = cc.CCBProxy:create()
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("MirroSelectCell loadccb error")
        return false
    end
    MyPrint("MirroSelectCell create success")
    self:setContentSize(CCSizeMake(MirroSelect_Cell_Width, MirroSelect_Cell_Height))
    self:addChild(nodeccb)
    self.ccbNode = nodeccb
    --初始化界面
    self.m_searchType = searchType
    self.m_clickArea = clickArea
    self.m_yesSprite:setVisible(false)
    self:setData()

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)

    self:setTouchEnabled(true)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(touchHandle)
    self:setSwallowsTouches(false)
    return true
end

function MirroSelectCell:setData()
    local pic = MirroSelectManager.getPicBySearchType(self.m_searchType)
    local name = MirroSelectManager.getNameBySearchType(self.m_searchType)
    self.unlockLevel = MirroSelectManager.getUnlockLevelBySearchType(self.m_searchType)

    local spr = CCLoadSprite:call("createSprite", pic)
    spr:setScale(0.5)
    self.m_picNode:removeAllChildren()
    self.m_picNode:addChild(spr)

    self.m_nameLabel:setString(getLang(name))

    if tonumber(mainCityLv) < tonumber(self.unlockLevel) then
        self.m_tipLabel:setString(getLang("138021",tostring(self.unlockLevel)))
        self.m_tipLabel:setPositionX(self.m_nameLabel:getPositionX() + self.m_nameLabel:getContentSize().width + 10)
    end
end

function MirroSelectCell:onEnter()
    self:register()
end

function MirroSelectCell:register()
    local function onRefresh( ref )
        if ref == nil then
            return;
        end

        ref = tolua.cast(ref, "CCString")
        if ref == nil then
            return
        end
        local searchType = ref:getCString()
        if searchType ~= tostring(self.m_searchType) then
            self.m_yesSprite:setVisible(false)
        end
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MirrorSelect_cell_select")
    MyPrint("MirroSelectCell:onEnter registerScriptObserver")
end

function MirroSelectCell:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MirrorSelect_cell_select")
end

function MirroSelectCell:onTouchBegan(x, y)
    self.m_startY = y
    if self.m_clickArea ~= nil and touchInside(self.m_clickArea, x, y) and touchInside(self.m_selectBg, x, y) then
        return true
    end
end

function MirroSelectCell:onTouchMoved(x, y)
end

function MirroSelectCell:onTouchEnded(x, y)
    if self.m_clickArea ~= nil and touchInside(self.m_clickArea, x, y) and touchInside(self.m_selectBg, x, y) and math.abs(y - self.m_startY) < 30 then
        if tonumber(mirroFindCount) >= tonumber(mirroMaxUseTime) then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("104745"))
            return
        end
        if tonumber(mainCityLv) < tonumber(self.unlockLevel) then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("104746", tostring(self.unlockLevel)))
            return
        end
        if self.m_yesSprite:isVisible() then
            self.m_yesSprite:setVisible(false)
            CCSafeNotificationCenter:call("postNotification", "MirrorSelect_cell_select", CCString:create("-1000"))
        else
            self.m_yesSprite:setVisible(true)
            CCSafeNotificationCenter:call("postNotification", "MirrorSelect_cell_select", CCString:create(tostring(self.m_searchType)))
        end
    end
end
------------------------------------------ MirroSelectCell End --------------------------------------------

------------------------------------------ MirroSelectView Start --------------------------------------------

function MirroSelectView:create(isNewMirror, itemId)
    local view = MirroSelectView.new()
    if view:initView(isNewMirror, itemId) == false then
        return nil
    end
    return view
end

function MirroSelectView:initView(isNewMirror, itemId)
    if self:init(true, 0) == false then
        MyPrint("MirroSelectView init error")
        return false
    end
    MyPrint("MirroSelectView init")
    self:setHDPanelFlag(true)

    self.m_isNewMirror = isNewMirror -- 新魔镜
    self.m_itemId = itemId
    if self.m_isNewMirror then
        CCLoadSprite:doResourceByCommonIndex(204, true)
    end

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/MagicMirrorView.ccbi"

    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("MirroSelectView loadccb error")
        return false
    end

    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    if self.m_bIsPad then
        nodeccb:setScale(2.0)
    else
        nodeccb:setScale(1.0)
    end
    self:setContentSize(cc.Director:getInstance():getIFWinSize())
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

        MyPrint("MirroSelectView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end

    --UI
    self.m_titleTTF:setString(getLang("104738"))
    self.m_descripTTF:setString(getLang(self.m_isNewMirror and "10200550" or "104742"))
    self.m_descrip2TTF:setString(getLang(self.m_isNewMirror and "10200551" or "104743"))
    self.m_descrip2TTF:setPositionY(self.m_descripTTF:getPositionY() - self.m_descripTTF:getContentSize().height - 5)
    CCCommonUtilsForLua:setButtonTitle(self.m_goBtn, getLang("104748"))

    self.m_countCircle = 0
    self.m_countNum = 5
    self.node_searching:setVisible(false)
    self.m_playerNode:setVisible(false)
    self.m_nowSelect = nil --当前种类
    self.m_itemUuId = nil --gameId 魔镜
    self.m_typeDialog = nil --dialog

    self.m_canClose = false
    self.m_goBtn:setEnabled(false)

    local itemInfo = ToolController:call("getToolInfoByIdForLua", self.m_isNewMirror and self.m_itemId or 211146)
    self.m_itemUuId = itemInfo:call("getUuid")
    MyPrint("MirroSelectView uuid : "..self.m_itemUuId)

    local curHeight = self.m_descripTTF:getContentSize().height
    curHeight = curHeight + 5
    curHeight = curHeight + self.m_descrip2TTF:getContentSize().height
    curHeight = curHeight + 5

    self.m_infoList:setPositionY(self.m_descripTTF:getPositionY() - curHeight)
    self.m_infoList:setContentSize(CCSize(self.m_infoList:getContentSize().width, math.max(10, 360 - curHeight)))

    -- local data = {MirroSelectType.WOOD,MirroSelectType.FOOD,MirroSelectType.IRON,MirroSelectType.STONE}

    local data = {}

    -- 新魔镜 增加搜索部队战斗力类型
    if self.m_isNewMirror then
        data[#data+1] = MirroSelectType.SOLDIER

        self.m_playerNodeArr = { self.m_playerNode1, self.m_playerNode2, self.m_playerNode3 }
        self.m_playerPicArr = { self.m_playerPic1, self.m_playerPic2, self.m_playerPic3 }
        self.m_playerNameArr = { self.m_playerName1, self.m_playerName2, self.m_playerName3 }
        self.m_playerIndexArr = {}
        self.m_playerPointArr = { self.m_playerPoint1, self.m_playerPoint2, self.m_playerPoint3 }
        self.m_posBGArr = { self.m_posBG1, self.m_posBG2, self.m_posBG3 }
        self.m_underlineSprArr = { self.m_underlineSpr1, self.m_underlineSpr2, self.m_underlineSpr3 }
    elseif CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_v3_on") then
        data[#data+1] = MirroSelectType.CIVFORTRESS
    end
    data[#data+1] = MirroSelectType.WOOD
    data[#data+1] = MirroSelectType.FOOD
    data[#data+1] = MirroSelectType.IRON
    data[#data+1] = MirroSelectType.STONE

    local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.m_infoList:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_infoList:addChild(scrollView);

        local cH = self.m_infoList:getContentSize().height
        local height = 0
        local mainNode = cc.Node:create();
        for i=1,#data do
            local cell = MirroSelectCell:create(data[i], self.m_infoList)
            mainNode:addChild(cell)
            height = height + MirroSelect_Cell_Height
            cell:setPosition(cc.p(0, 0 - height))
        end

        scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, height))
        scrollView:setContentSize(CCSize(MirroSelect_Cell_Width,height))
        scrollView:setContentOffset(CCPoint(0, cH - height))
        scrollView:setTouchEnabled(true)
    end

    return true
end

function MirroSelectView:onGoClick( )
    local pic = MirroSelectManager.getPicBySearchType(self.m_nowSelect)
    local name = MirroSelectManager.getNameBySearchType(self.m_nowSelect)
    self.m_typeDialog = getLang(name)
    self.txt_searchCount:setString(getLang("104747",self.m_typeDialog)..self.m_countNum)
    -- MyPrint("MirroSelectView:onGoClick self.m_nowSelect "..self.m_nowSelect.."self.m_itemUuId: "..self.m_itemUuId.."self.m_typeDialog "..self.m_typeDialog)
    if self.m_nowSelect and self.m_itemUuId and self.m_typeDialog  then
        MirroSelectManager.searchMirro(self.m_nowSelect, self.m_itemUuId,self.m_typeDialog, self.m_isNewMirror, self.m_itemId)
        local spr = CCLoadSprite:createSprite(pic)
        self.pic_item:removeAllChildren() 
        self.pic_item:addChild(spr)
        self.m_infoList:removeAllChildren()
        self.node_searching:setVisible(true)
        self.m_searchNode:setVisible(false)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("104743"))
    end
end

function MirroSelectView:update(dt)
    if self.node_searching:isVisible() then
        self.m_countNum = self.m_countNum - 1
        self.m_countNum = math.max(0,self.m_countNum)
        local countStr = tostring(self.m_countNum)
        if self.m_countNum == 0 then
            countStr = ""
        end
        self.txt_searchCount:setString(getLang("104747",self.m_typeDialog)..countStr)
        if self.m_countNum == 0 then
            MyPrint("MirroSelectView close")
            -- self:call("closeSelf")       
            self.m_canClose = true
            if self.m_dataBack then
                self.node_searching:setVisible(false)
                self.m_searchNode:setVisible(false)
                if not self.m_isNewMirror then
                    self.m_playerNode:setVisible(true)
                end
            end
        end
        --action
        self.m_countCircle = self.m_countCircle + 1
        x = math.sin(circleMoveAngle * self.m_countCircle) * circleRadius + self.pic_item:getPositionX()
        y = math.cos(circleMoveAngle * self.m_countCircle) * circleRadius + self.pic_item:getPositionY()
        self.pic_searching:setPosition(CCPoint(x,y))
    end
end

function MirroSelectView:onClickFAQ( )
    LuaController:call("showFAQ","")
end

function MirroSelectView:onclickFav( )
    -- PopupViewController::getInstance()->addPopupInView(FavoriteList::create(),false);

    MyPrint("FavoriteList:open")
    
    CCSafeNotificationCenter:call("postNotification", 'ActiveSkillView.onCloseClick', nil)
    self:call("closeSelf")

    if CCCommonUtilsForLua:isFunOpenByKey("FavoriteList_v2")then
		local view = Drequire("game.WorldMapView.FavoriteListView_v2").create()
		PopupViewController:addPopupView(view)
	else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("FavoriteList"), "name")
        dict:setObject(CCString:create("3"), "openNum")
        LuaController:call("openPopViewInLua", dict)
    end
end

function MirroSelectView:setPlayerInfo(dict)
    local params = dict:objectForKey("params")
    if nil == params then
        dump("MirroSelectView:setPlayerInfo no params...")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    params = dictToLuaTable(params)

    local pic = params.pic
    if pic == "" or pic == "0" then
        pic = "g044"
    end
    pic = pic..".png"
    local spr = CCLoadSprite:call("createSprite", pic, 9)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100, true)
    self.m_playerPic:removeAllChildren()
    self.m_playerPic:addChild(spr)
    local picVer = tonumber(params.picVer)
    local uid = params.uid
    if CCCommonUtilsForLua:call("isUseCustomPic", tonumber(picVer)) then
        local headImgNode = HFHeadImgNode:call("create")
        if headImgNode ~= nil then
            headImgNode:call("initHeadImgUrl2", self.m_playerPic, CCCommonUtilsForLua:call("getCustomPicUrl", uid, tonumber(picVer)), 1.0, 100, true)
        end
    end

    local allianceName = params.allianceName
    local userName = params.userName
    if allianceName ~= nil then
        userName = "("..tostring(allianceName)..")"..tostring(userName)
    end
    self.m_playerName:setString(userName)

    local point = WorldController:call("getPointByIndex", tonumber(params.point))
    self.m_playerIndex = params.point
    self.m_playerPoint:setString(getLang("105521", tostring(point.x), tostring(point.y)))
    self.m_posBG:setContentSize(CCSize(self.m_playerPoint:getContentSize().width, self.m_posBG:getContentSize().height))
    self.m_underlineSpr:setContentSize(CCSize(self.m_playerPoint:getContentSize().width, self.m_underlineSpr:getContentSize().height))
    self.m_playerTips:setString(getLang("104758"))
end

function MirroSelectView:setPlayerInfoForNew(dict)
    local paramsTbl = dict:objectForKey("params")
    if nil == paramsTbl then
        dump("MirroSelectView:setPlayerInfo no params...")
        return true
    end
    paramsTbl = tolua.cast(paramsTbl, "CCDictionary")
    paramsTbl = dictToLuaTable(paramsTbl)

    self.m_playerNode:setVisible(false)
    for index, playerNode in ipairs(self.m_playerNodeArr) do
        playerNode:setVisible(false)
    end

    for index, params in ipairs(paramsTbl.points or {}) do
        self.m_playerNodeArr[index]:setVisible(true)

        local pic = params.pic
        if pic == "" or pic == "0" then
            pic = "g044"
        end
        pic = pic..".png"
        local spr = CCLoadSprite:call("createSprite", pic, 9)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100, true)
        self.m_playerPicArr[index]:removeAllChildren()
        self.m_playerPicArr[index]:addChild(spr)
        local picVer = tonumber(params.picVer)
        local uid = params.uid
        if CCCommonUtilsForLua:call("isUseCustomPic", tonumber(picVer)) then
            local headImgNode = HFHeadImgNode:call("create")
            if headImgNode ~= nil then
                headImgNode:call("initHeadImgUrl2", self.m_playerPicArr[index], CCCommonUtilsForLua:call("getCustomPicUrl", uid, tonumber(picVer)), 1.0, 100, true)
            end
        end
    
        local allianceName = params.allianceName
        local userName = params.userName
        if allianceName ~= nil then
            userName = "("..tostring(allianceName)..")"..tostring(userName)
        end
        self.m_playerNameArr[index]:setString(userName)
    
        local point = WorldController:call("getPointByIndex", tonumber(params.point))
        self.m_playerIndexArr[index] = params.point
        self.m_playerPointArr[index]:setString(getLang("105521", tostring(point.x), tostring(point.y)))
        self.m_posBGArr[index]:setContentSize(CCSize(self.m_playerPointArr[index]:getContentSize().width, self.m_posBGArr[index]:getContentSize().height))
        self.m_underlineSprArr[index]:setContentSize(CCSize(self.m_playerPointArr[index]:getContentSize().width, self.m_underlineSprArr[index]:getContentSize().height))
    end
    self.m_playerTipsNew:setString(getLang("104758"))
    self.m_playerTipsNew:setVisible(true)
end

function MirroSelectView:onEnter()
    self:register()
    self = tolua.cast(self, "PopupBaseView")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.1, false)

end

function MirroSelectView:register()
    local function onHandleCanSelect( ref )
        if ref == nil then
            return;
        end

        ref = tolua.cast(ref, "CCString")
        local searchType = ref:getCString()
        self.m_nowSelect = tonumber(searchType)

        if self.m_nowSelect == -1000 then
            self.m_goBtn:setEnabled(false)
        else
            self.m_goBtn:setEnabled(true)
        end
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onHandleCanSelect)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MirrorSelect_cell_select")
    local function onRefresh( ref )
        MyPrint("MirroSelectView:onRefresh")
        self.m_dataBack = true
        
        if self.m_isNewMirror then
            self:setPlayerInfoForNew(ref)
        else
            self:setPlayerInfo(ref)
        end
    end    

    local handler1 = self:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "mirro_select_refresh")

    local function onCloseSelf( ref )
        MyPrint("MirroSelectView:onCloseSelf")
        self:call("closeSelf")
    end    

    local handler2 = self:registerHandler(onCloseSelf)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "mirro_select_close")

    MyPrint("MirroSelectView:onEnter registerScriptObserver")
end

function MirroSelectView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "mirro_select_refresh")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MirrorSelect_cell_select")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "mirro_select_close")
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end

function MirroSelectView:onTouchBegan(x, y)
    self.touchType = -1
    if touchInside(self.m_touchNode, x, y) == false then
        if self.node_searching:isVisible() == false then
            self.touchType = 1
        elseif self.m_canClose then
            self.touchType = 2
        end
    end
    return true
end

function MirroSelectView:onTouchMoved(x, y)
end

function MirroSelectView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.m_touchNode, x, y) == false and self.node_searching:isVisible() == false then
        MyPrint("MirroSelectView:onTouchEnded touchInside m_touchNode")
        self:call("closeSelf")
    elseif self.touchType == 2 and touchInside(self.m_touchNode,x,y) == false and self.node_searching:isVisible() and self.m_canClose then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("104755"))
        self:call("closeSelf")
    elseif touchInside(self.m_posBG,x,y) and self.m_playerNode:isVisible() then
        if SceneController:call("getCurrentSceneId") == 11 then
            local point = WorldController:call("getPointByIndex", tonumber(self.m_playerIndex))
            WorldMapView:call("gotoTilePoint", point)
        else
            SceneController:call("gotoScene", 11, false, true, tonumber(self.m_playerIndex))
        end
        PopupViewController:call("forceClearAll", true)
    else
        for index, playerNode in ipairs(self.m_playerNodeArr) do
            if touchInside(playerNode, x, y) and playerNode:isVisible() then
                if SceneController:call("getCurrentSceneId") == 11 then
                    local point = WorldController:call("getPointByIndex", tonumber(self.m_playerIndexArr[index]))
                    WorldMapView:call("gotoTilePoint", point)
                else
                    SceneController:call("gotoScene", 11, false, true, tonumber(self.m_playerIndexArr[index]))
                end
                PopupViewController:call("forceClearAll", true)
                return
            end
        end
    end
end


-------------------------------------------
-- [awen] 只展示魔镜结果，用于英雄技能
function MirroSelectView:create2( dict )
    local view = MirroSelectView.new()
    if view:initView2(dict) == false then
        return nil
    end
    return view
end

function MirroSelectView:initView2( dict )
    if self:init(true, 0) == false then
        MyPrint("MirroSelectView init error")
        return false
    end
    MyPrint("MirroSelectView init")
    self:setHDPanelFlag(true)
    
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/MagicMirrorView.ccbi"

    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("MirroSelectView loadccb error")
        return false
    end

    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    if self.m_bIsPad then
        nodeccb:setScale(2.0)
    else
        nodeccb:setScale(1.0)
    end
    self:setContentSize(cc.Director:getInstance():getIFWinSize())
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

        MyPrint("MirroSelectView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end

    --UI
    self.m_titleTTF:setString(getLang("104738"))

    self.m_countCircle = 0
    self.m_countNum = 5
    self.m_searchNode:setVisible(false)
    self.node_searching:setVisible(false)
    self.m_playerNode:setVisible(true)
    self.m_nowSelect = nil --当前种类
    self.m_itemUuId = nil --gameId 魔镜
    self.m_typeDialog = nil --dialog

    self.m_canClose = false

    self:setPlayerInfo(dict)
    return true
end




return MirroSelectView

