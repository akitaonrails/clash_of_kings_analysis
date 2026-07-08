CenterAreaListView = class("CenterAreaListView", function()
        return PopupBaseView:create()
    end
)
CenterAreaListView.__index = CenterAreaListView

-------------------------------------------- GetCenterAreaCMD Start --------------------------------------------
local CENTERAREA_LIST_COMMAND = ""
local CENTERAREA_LIST_GETDATA = "centerArea_get_data"
local CenterAreaListCommand = class("CenterAreaListCommand", LuaCommandBase)

function CenterAreaListCommand.create(serverId)
    local ret = CenterAreaListCommand.new()
    ret:putParam("serverId", CCInteger:create(serverId))
    ret:initWithName(CENTERAREA_LIST_COMMAND)
    return ret
end

function CenterAreaListCommand:handleReceive(dict)
    MyPrint("CenterAreaListCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= CENTERAREA_LIST_COMMAND then
        MyPrint("CenterAreaListCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("CenterAreaListCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"CenterAreaListCommand tbl")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    CCSafeNotificationCenter:call("postNotification", CENTERAREA_LIST_GETDATA, params)
    return true
end

------------------------------------------ GetCenterAreaCMD End --------------------------------------
------------------------------------------ CenterAreaListCell Start --------------------------------------------
local CenterAreaListCell = class("CenterAreaListCell", function()
    return cc.Layer:create()
end)

function CenterAreaListCell:create(cellId)
    local ret = CenterAreaListCell.new()
    if ret:init(cellId) == false then
        return nil
    end
    return ret
end

function CenterAreaListCell:init(cellId)
    --初始化界面
    MyPrint("CenterAreaListCell init start")
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/CenterAreaListCell.ccbi"
    self.m_bIsPad = m_bIsPad
    if self.m_bIsPad then
        ccbiURL = "hdccbi/CenterAreaListCell.ccbi"
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("CenterAreaListCell loadccb error")
        return false
    end
    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)
    self.ccbNode = nodeccb
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)
    self.m_cellId = cellId
    self:setData()
    return true
end

function CenterAreaListCell:setData()
    MyPrint("CenterAreaListCell setData start "..self.m_cellId)
end

function CenterAreaListCell:onTouchBegan(x, y)
    if isTouchInside(self.m_hintBGNode, x, y) then
        MyPrint("isTouchInside")
        self.m_startPoint = {["x"] = x, ["y"] = y}
        return true
    end
    return false
end

function CenterAreaListCell:onTouchMoved(x, y)
end

function CenterAreaListCell:onTouchEnded(x, y)
    if (math.abs(x-self.m_startPoint.x) > 10 or math.abs(y-self.m_startPoint.y) > 10) then
        return
    end
    if isTouchInside(self.m_hintBGNode, x, y) then
        local lua_path = "game.KingdomMiracle.CenterAreaListPopUpView"
        package.loaded[lua_path] = nil
        require(lua_path)
        PopupViewController:addPopupView(CenterAreaListPopUpView:create())
    end
end

------------------------------------------ CenterAreaListCell End --------------------------------------------

------------------------------------------ CenterAreaListView Start --------------------------------------------

function CenterAreaListView:create(serverId)
    local view = CenterAreaListView.new()
    if view:initView(serverId) == false then
        return nil
    end
    return view
end

function CenterAreaListView:initView(serverId)
    if self:init(true, 0) == false then
        MyPrint("CenterAreaListView init error")
        return false
    end
    MyPrint("CenterAreaListView init succese!")

--加载动态资源
    -- CCLoadSprite:call("loadDynamicResourceByName", "newHero")
    -- callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
    self:setHDPanelFlag(true)
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/CenterAreaListView.ccbi"
    self.m_bIsPad = m_bIsPad
    if self.m_bIsPad then
        ccbiURL = "hdccbi/CenterAreaListView.ccbi"
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("CenterAreaListView loadccb error")
        return false
    end
    self:setContentSize(nodeccb:getContentSize())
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
    local addHeight = self:call("getExtendHeight")
    self.m_infoList:setPositionY(self.m_infoList:getPositionY() - addHeight)
    self.m_infoList:setContentSize(cc.size(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height + addHeight))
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
        MyPrint("CenterAreaListView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
        touchif:comFunc("setTouchEnabled", dic1)
    end
    local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    layer:setPositionY(-addHeight)
    self:addChild(layer,-999)
    local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.m_infoList:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_infoList:addChild(scrollView);
        local function scrollViewDidScroll( view )
            return self:scrollViewDidScroll(view)
        end
        scrollView:setDelegate()
        scrollView:registerScriptHandler(scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
    end
    self.scrollView = scrollView
    self.scrollView:setTouchEnabled(true)   
    self.m_serverId = serverId
    --cjytest
    self:refreshView()
    -- local getDataCMD = CenterAreaListCommand.create(self.m_serverId)
    -- getDataCMD:send()
    return true
end

function CenterAreaListView:refreshView()
    -- if not ref then
    --     MyPrint("ref is nil")
    --     return
    -- end
    -- local tbl = dictToLuaTable(ref)   
    -- dump(tbl,"MiracleDetailView tbl")
    -- if tbl.list then
    --     self.m_dataList = tbl.list
    -- else
    --     return
    -- end
    -- if self.scrollView ~= nil and self.m_datalist then
    if self.scrollView ~= nil then
        self.scrollView:getContainer():removeAllChildren()
        local cH = self.m_infoList:getContentSize().height
        local height = 0
        local mainNode = cc.Node:create();
        -- for i,v in ipairs(self.m_dataList) do--cjytest
        for i=1,10 do
            local cell = CenterAreaListCell:create(i)
            if cell then
                mainNode:addChild(cell)
                height = height + cell:getContentSize().height
                cell:setPosition(cc.p(0, 0 - height))
            end                           
        end
        self.scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, height))
        self.scrollView:setContentSize(cc.size(self.m_infoList:getContentSize().width,height))
        self.scrollView:setContentOffset(cc.p(0, cH - height))
    end
end

function CenterAreaListView:scrollViewDidScroll( view )
end

function CenterAreaListView:onEnter()
    MyPrint("CenterAreaListView:onEnter")
    local function onRefresh( ref )
        self:refreshView()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, CENTERAREA_LIST_GETDATA)
    MyPrint("CenterAreaListView:onEnter registerScriptObserver")
end

function CenterAreaListView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "CenterAreaListView_refresh")
end

function CenterAreaListView:onTouchBegan(x, y)
    return true
end

function CenterAreaListView:onTouchMoved(x, y)
end

function CenterAreaListView:onTouchEnded(x, y)
  
end

function CenterAreaListView:onTipBtnClick()
    LuaController:call("showFAQ","45251")
end

return CenterAreaListView







