--[[
    文明堡垒分城详情界面
    2018.9.19   Awen
]]
local CivFortress2DetailView = class("CivFortress2DetailView", function()
        return ArcPopupBaseView:call("create", 1)
    end
)

CivFortress2DetailView.__index = CivFortress2DetailView
ccb["CivFortress2DetailView"] = ccb["CivFortress2DetailView"] or {}
------------------------------------
function CivFortress2DetailView:create()
    local view = CivFortress2DetailView.new()
    Drequire("game.CivFortress2.CivFortress2DetailView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function CivFortress2DetailView:initView()
    --这个data？？？哪来的？
    if data then
        self.m_buildId = data.buildingKey or FUN_CIV_BUILD_MAIN_ID
    else
        self.m_buildId = FUN_CIV_BUILD_MAIN_ID
    end    

    local state = CivFortressController:getCivFortressStatus() --0:未放置
    if state == 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("310224"))  --310224=文明堡垒未放置，无法查看
        return false
    end

    if FunBuildController:call("getFunBuildForCivByPos", 100)==nil or CivFortress2Controller:getReGet() then
        FunBuildController:call("reqCivFortressInfo")
        CivFortress2Controller:setReGet(false)
    else
        self:refresh()
    end
    
    return true
end

function CivFortress2DetailView:refresh(  )
    local _buildInfo = FunBuildController:call("getFunBuildForCivByPos", 100)
    self.ui.m_nameLabel:setString(getLang(_buildInfo:getProperty('name')))
    local buildLevel = _buildInfo:getProperty('level')
    self.ui.m_lvLabel:setString("LV." .. buildLevel)
    
    local _scrollView = cc.ScrollView:create()
    local _viewSize = self.ui.m_nodeFlag:getContentSize()
    _scrollView:setViewSize(_viewSize)
    _scrollView:setScale(1.0)
    _scrollView:ignoreAnchorPointForPosition(true)
    _scrollView:setDirection(1)
    _scrollView:setClippingToBounds(true)
    _scrollView:setBounceable(true)
    self.ui.m_nodeFlag:removeAllChildren()
    self.ui.m_nodeFlag:addChild(_scrollView)
    
    local _flagText = cc.Label:createWithSystemFont("", "Helvetica", 18);
    _flagText:setString(getLang(_buildInfo:getProperty("description")))
    _flagText:setColor(cc.c3b(61, 146, 198))
    _flagText:setPosition(cc.p(0, 0))
    _flagText:setAnchorPoint(cc.p(0, 0.5))
    _flagText:setDimensions(_viewSize.width, 0)
    _scrollView:addChild(_flagText)
    _scrollView:setContentSize(_flagText:getContentSize())
    _scrollView:setContentOffset(cc.p(0, _viewSize.height - _flagText:getContentSize().height))
    
    local listSize = self.ui.m_listScrollNode:getContentSize()
    self.ui.m_listScrollView:setContentSize(listSize)
    
    local _buildFrameName = string.format('%s_%d.png', _buildInfo:getProperty('pic'), GlobalData:call("shared"):getProperty("contryResType"))
    local _buildFrame = CCLoadSprite:call("getSF", _buildFrameName)
    if _buildFrame then
        self.ui.m_sprBuilding:setSpriteFrame(_buildFrame)
    end
    
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("civilization_fortress")
    local _itemData = nil
    for k,v in pairs(_xmlData) do
        if tonumber(v.level) == buildLevel then
            _itemData = v
            break
        end
    end
    
    if _itemData then
        self.ui.m_resLabel:setString(getLang("310005")) -- 310005=放置所需资源:
    
        -- 木材
        local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
        local wood = resourceInfo:call("totalWood")
    
        if wood < tonumber(_itemData.wood) then
            self.ui.m_iconNumLabel1:setColor(cc.c3b(255, 0, 0))
        else
            self.ui.m_iconNumLabel1:setColor(cc.c3b(0, 255, 0))
        end
        self.ui.m_iconNumLabel1:setString(CC_ITOA_K(wood) .. "/" .. _itemData.wood)
    
        -- 铁
        if tonumber(_itemData.iron) > 0 then
            local iron = resourceInfo:call("totalIron")
    
            self.ui.m_resNode2:setVisible(true)
            self.ui.m_iconNumLabel2:setString(tostring(CC_ITOA_K(iron) .. "/" .. _itemData.iron))
            if iron < tonumber(_itemData.iron) then
                self.ui.m_iconNumLabel2:setColor(cc.c3b(255, 0, 0))
            else
                self.ui.m_iconNumLabel2:setColor(cc.c3b(0, 255, 0))
            end
        else
            self.ui.m_resNode2:setVisible(false)
        end
    
        -- 积分
        local score = CivilizationController:getCivilizationScore()
        self.ui.m_iconNumLabel3:setString(score .. "/" .. _itemData.integral)
        if score < tonumber(_itemData.integral) then
            self.ui.m_iconNumLabel3:setColor(cc.c3b(255, 0, 0))
        else
            self.ui.m_iconNumLabel3:setColor(cc.c3b(0, 255, 0))
        end
    end
    
    -- 按钮
    self.ui.m_moreLabel:setString(getLang("102105"))    --102105=更多信息
    local _data = CivFortressController:getCivFortressInfo()
    if _data then
        if _data.status == 0 then
            self.ui.m_placeLabel:setString(getLang("111525"))   --111525=放置
            self.ui.m_stateLabel:setString(getLang("310006"))   -- 310006=文明堡垒可放置
        else
            self.ui.m_placeLabel:setString(getLang("115018"))   --115018=查看
            self.ui.m_stateLabel:setString(getLang("310007"))   -- 310007=文明堡垒已放置
        end
    else
        self.ui.m_placeLabel:setString(getLang("111525"))   --111525=放置
    end
end

function CivFortress2DetailView:onGetDataBack()
    self.v_data = CivFortressController:getCivFortressInfo()
    dump(self.v_data, "CivFortress2DetailView:onGetDataBack data is: ")
    if self.v_data == nil then
        CivFortressController:getCivFortressInfoCmd()
        return
    end
end

-- 点击放置或查看
function CivFortress2DetailView:onPlaceButtonClick()
    if self.v_data.status == 0 then
        -- 放置
        CivFortressController:placeCivFortress()
    else
        CivFortressController:viewCivFortress()
    end
end

-- 点击更多信息
function CivFortress2DetailView:onMoreButtonClick()
    dump("CivFortress2DetailView:onMoreButtonClic~~~~~~~~~")
    local view = BuildMoreInfoView:call("create", self.m_buildId)
    PopupViewController:call("addPopupView", view)
end

-- 点击帮助
function CivFortress2DetailView:onTipBtnClick()
    LuaController:call("showFAQ", "45277")
end

function CivFortress2DetailView:onEnter()
    -- 数据接收
    registerScriptObserver(self, self.onGetDataBack, CivFortressController.getInfoNotifyKey)
    registerScriptObserver(self, self.refresh, 'CivFortress2DetailView:refresh')
    self:onGetDataBack()
    
    CCSafeNotificationCenter:call("postNotification", "msg_main_scence_savePos")
end

function CivFortress2DetailView:onExit()
    unregisterScriptObserver(self, CivFortressController.getInfoNotifyKey)
    unregisterScriptObserver(self, 'CivFortress2DetailView:refresh')
end

function CivFortress2DetailView:onTouchBegan(x, y)
    return true
end

function CivFortress2DetailView:onTouchMoved(x, y)
end

function CivFortress2DetailView:onTouchEnded(x, y)
end

return CivFortress2DetailView 