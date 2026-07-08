--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                     区域 房间地图 界面                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ArkhamFactoryRoomMapView = class("ArkhamFactoryRoomMapView",
function()
    return PopupBaseView:create()
end
)

--[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryRoomMapView:create(areaId, roomId, netData)
    CCLoadSprite:call("loadDynamicResourceByName", "ArkhamFactory_face")
    local view = ArkhamFactoryRoomMapView.new()
    Drequire("game.ArkhamFactory.MapView.ArkhamFactoryRoomMapView_ui"):create(view, 5)
    if view:initView(areaId, roomId, netData) then
        return view
    end
end

--[[********************************************************************************************
* initView -- 初始化试图                                                                        *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapView:initView(areaId, roomId, netData)
    gNotifierCenter:listen(Events.UpdateAreaEffect,       self.updateAreaEffect,       self)
    gNotifierCenter:listen(Events.OnRoomUnLock,           self.onRoomUnLock,           self)
    gNotifierCenter:listen(Events.OnClosePrevRoomMapView, self.OnClosePrevRoomMapView, self)

    local config = ArkhamFactoryController:findAreaConfigById(areaId)
    if config == nil then return false end
    -- self:call("setTitleName", getLang(config.area_name))
    self.ui.m_popupTitleName:setString(getLang(config.area_name))

    self.areaId = areaId
    self.enterRoomId = roomId
    self.netData = netData
    self.needRedraw = false

    -- 地图滚动框
    local viewSize = self:getContentSize()
    local windowHeight = viewSize.height
    local scrollViewPosY = viewSize.height - 124 - ArkhamFactoryController:getRoomMapHeight()
    viewSize.height = ArkhamFactoryController:getRoomMapHeight()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(2)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(false)

    self.ui.m_mapRoot:setPositionY(scrollViewPosY)
    self.ui.m_mapRoot:addChild(scrollView)

    -- roomMap
    self.map = Drequire("game.ArkhamFactory.Room.RoomMapNode").new()
    self.map:createView(roomId, self.netData.roomArr, true, true)
    self.map:setPositionX( self.map.posLeft * -1 + ArkhamFactoryController:getRoomWidth()/2 )
    self.map:setPositionY( self.map.posBottom * -1 + ArkhamFactoryController:getRoomHeight()/2 )

    local contentSize = cc.size( self.map:getMapWidth(), self.map:getMapHeight() )
    --dump(contentSize, "房间地图尺寸")
    scrollView:setContentSize(contentSize)

    if contentSize.width <= viewSize.width and contentSize.height <= viewSize.height then 
        scrollView:setTouchEnabled(false)
        --将内容放到 scrollView 正中央
        self.map:setPosition(cc.p(self.map:getPositionX()+viewSize.width/2 - self.map:getMapWidth()/2, 
                                self.map:getPositionY()+viewSize.height/2-self.map:getMapHeight()/2))
    else
        scrollView:setTouchEnabled(true)
        --定位到进入时的房间
        scrollView:setContentOffset(CCPoint(
            self.map.posLeft + viewSize.width/2 - ArkhamFactoryController:getRoomWidth()/2, 
            self.map.posBottom + viewSize.height/2 - ArkhamFactoryController:getRoomHeight()/2))
    end

    scrollView:addChild(self.map)

    --作用号信息区域

    self.ui.m_infoRoot:setPositionY(scrollViewPosY)
    
    --背景图 剩余高度 / 背景原始高度
    local bgScale = (scrollViewPosY - 70) / self.ui.m_effectContentBg:getContentSize().height
    self.ui.m_effectContentBg:setScaleY(bgScale)

    --作用号显示列表
    self.ui.m_effectList:setViewSize(cc.size(616, scrollViewPosY-168))
    self.ui.m_effectList:setPositionY(scrollViewPosY*-1 + self.ui.m_infoRoot:getContentSize().height+26)

    --切换按钮
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_areaEffect, getLang("672456")) --672456=区域增益
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_facilityEffect, getLang("672457")) --672457=区域生产
    self.ui.m_areaEffect:setEnabled(false)

    --1是区域增益 2是区域生产
    self.curEffectType = 1

    ArkhamFactoryController:ReqUpdateAreaEffect(self.areaId)
    return true
end

--[[********************************************************************************************
* updateEffectView -- 更新作用号 相关视图                                                        *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapView:updateEffectView()
    if self.areaId == nil then return end
    --刷新作用号相关视图

    -- 672454=设施等级Lv.{0}
    local areaLevel = ArkhamFactoryController:getAreaLevelById(self.areaId)
    self.ui.m_effecTitle:setString(getLang("672455", areaLevel)) --672455=区域等级Lv.{0}

    local effects = nil 
    if self.curEffectType == 1 then 
        effects = self.effectData.areaEffect
        -- self.ui.m_effecTitle:setString("增益总览 没多语言")
    else
        effects = self.effectData.facilityEffect
        -- self.ui.m_effecTitle:setString("生产总览 没多语言")
    end
    local data = {}
    for k, v in pairs(effects) do
        local d = {}
        d.effectId = k
        d.value = v
		table.insert(data, d)
	end
    self:updateResourceView()

    self.ui:setTableViewDataSource("m_effectList", data)
end

--[[********************************************************************************************
* updateResourceView -- 更新顶部资源数量视图                                                     *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapView:updateResourceView()
    local res = ArkhamFactoryController:getResourceDataByAreaId(self.areaId)
    if res == nil then
        return
    end

    self.ui.m_resContent:removeAllChildren()
    self.resourceIconDic = nil

    if self.resourceIconDic == nil then 
        self.resourceIconDic = {}
        for _, v in pairs(res) do
            --dump(v.resourceType, "初始化图标")
            self.resourceIconDic[v.resourceType] = Drequire("game.ArkhamFactory.MapView.ArkhamFactoryRoomMapResourceNode").new()
            self.resourceIconDic[v.resourceType]:initView(v.resourceType, 36, 30, 20)
            self.ui.m_resContent:addChild(self.resourceIconDic[v.resourceType])
        end
    end
    local array = {}
    for key, value in pairs(self.resourceIconDic) do
        array[tonumber(key)] = value
    end
    array = ArkhamFactoryController:getRoomResourceOrder(self.areaId,array)
    --更新数据并布局
    local i = 0
    local w = 0
    for _, v in pairs(array) do
        v:updateView()
        w = w + v:getMaxWidth()
        i = i + 1
    end

    local space = (640 - w)/(i+1)
    local curX = space
    for _, v in pairs(array) do
        v:setPositionX(curX)
        curX = curX + space + v:getMaxWidth()
    end
end

--[[********************************************************************************************
* updateAreaEffect -- UpdateAreaEffect 消息回调函数 更新作用号                                    *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapView:updateAreaEffect(effectData)
    if self.areaId == effectData.areaId then 
        self.effectData = effectData
        self:updateEffectView()
    end
end

--[[********************************************************************************************
 * onRoomUnLock -- 当房间解锁消息 OnRoomUnLock 发送时，触发此函数                                   *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryRoomMapView:onRoomUnLock(roomData)
    --dump(roomData, "房间地图收到解锁通知，收到的数据")
    if self.map ~= nil and roomData ~= nil then 
        if roomData.unlocked == "1" then 
            self.map:onRoomUnLock(roomData.roomId)
        end
    end
end

function ArkhamFactoryRoomMapView:onAreaEffect()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.curEffectType = 1
    self.ui.m_areaEffect:setEnabled(false)
    self.ui.m_facilityEffect:setEnabled(true)
    self:updateEffectView()
end

function ArkhamFactoryRoomMapView:onFacilityEffect()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.curEffectType = 2
    self.ui.m_areaEffect:setEnabled(true)
    self.ui.m_facilityEffect:setEnabled(false)
    self:updateEffectView()
end

--[[********************************************************************************************
* OnClosePrevRoomMapView -- 关闭当前页面                                                        *
*                           在跳转到其他区域房间时，会触发OnClosePrevRoomMapView消息,调用此函数      *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapView:OnClosePrevRoomMapView()
    -- self:call("closeSelf")
    PopupViewController:call("goBackPopupView")
end

--[[********************************************************************************************
* onPopupReturnClick -- 左上角 back 键                                                         *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapView:onPopupReturnClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("goBackPopupView")
end

--[[********************************************************************************************
* onOpenResourceView -- 顶部资源显示部分，点击打开 炼金资源 面板                                    *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapView:onOpenResourceView()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.ArkhamFactory.ResourceView.ArkhamResourceView"):create(nil, self.areaId)
    PopupViewController:addPopupInView(view)
end

--[[********************************************************************************************
* onHelpBtnClick -- 右上角叹号按钮，打开等级信息面板                                               *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapView:onHelpBtnClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    --显示当前区域等级信息
    local view = Drequire("game.ArkhamFactory.MapView.ArkhamAreaLevelInfoView"):create(self.areaId)
    PopupViewController:addPopupView(view)
end

--[[********************************************************************************************
* onCleanup -- onCleanup生命周期                                                               *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapView:onCleanup()
    gNotifierCenter:ignore(Events.UpdateAreaEffect,       self.updateAreaEffect,       self)
    gNotifierCenter:ignore(Events.OnRoomUnLock,           self.onRoomUnLock,           self)
    gNotifierCenter:ignore(Events.OnClosePrevRoomMapView, self.OnClosePrevRoomMapView, self)
    if self.map ~= nil then 
        self.map:onCleanup()
    end
end

function ArkhamFactoryRoomMapView:OnReDrawRoomMap()
    if self.map ~= nil then 
        self.map:reDraw()
    end
end

--[[********************************************************************************************
* onEnter -- onEnter生命周期                                                                    *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapView:onEnter()
    if self.needRedraw then 
        self.needRedraw = false;
        if self.map ~= nil then 
            self.map:reDraw()
        end
    end
    gNotifierCenter:listen(Events.OnReDrawRoomMap, self.OnReDrawRoomMap, self)
    self:updateResourceView()
    registerScriptObserver(self, self.updateResourceView, "ArkhanResourceChange")
end

--[[********************************************************************************************
* onExit -- onExit生命周期                                                                      *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryRoomMapView:onExit()
    self.needRedraw = true
    gNotifierCenter:ignore(Events.OnReDrawRoomMap, self.OnReDrawRoomMap, self)
    unregisterScriptObserver(self, "ArkhanResourceChange")
end

return ArkhamFactoryRoomMapView