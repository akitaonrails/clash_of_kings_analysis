--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           区域界面                                           *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ArkhamFactoryAreaListView = class("ArkhamFactoryAreaListView",
function()
    return PopupBaseView:create()
end
)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryAreaListView:create(areaArr)
    CCLoadSprite:call("loadDynamicResourceByName", "ArkhamFactory_face")
    local view = ArkhamFactoryAreaListView.new()
    Drequire("game.ArkhamFactory.View.ArkhamFactoryAreaListView_ui"):create(view, 1)
    if view:initView(areaArr) then
        return view
    end
end

--[[********************************************************************************************
* initView -- 初始化试图                                                                        *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaListView:initView(areaArr)
    gNotifierCenter:listen(Events.OnAreaUnLock, self.areaUnLock, self)
    
    -- self:setTitleName(getLang("672451"))
    self.ui.m_titleTxt:setString(getLang("672451")) --672451=地下炼金工厂
    --目前整个模块仅支持一个区域列表，所以下面的区域地图背景和表结构只支持全局唯一一张
    CCLoadSprite:call("doResourceByCommonIndex", 666, true)
    CCLoadSprite:call("doResourceByCommonIndex", 601, true)

    local viewSize = self:getContentSize()

    --背景
    local bg = ArkhamFactoryController:getSpriteRes("akbg")
    bg:setAnchorPoint(cc.p(0, 0))
    local scale = viewSize.height / bg:getContentSize().height
    bg:setScaleY(scale)
    self.ui.m_root:addChild(bg)

    viewSize.height = viewSize.height - 80
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(2)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(false)
    self.ui.m_root:addChild(scrollView)

    self.scrollView = scrollView

    self.rootNode = cc.Node:create()

    --区域地图
    self.areaMap = Drequire("game.ArkhamFactory.View.ArkhamFactoryAreaNodeMap").new()
    self.areaMap:createView(areaArr)
    self.rootNode:addChild( self.areaMap )

    --放到滚动框里
    self:resetScrollViewContentSize()
    

    --定位到进入时的区域, 就是区域 根节点的坐标位置
    -- scrollView:setContentOffset(CCPoint(
    --     self.areaMap.startX * -1 + viewSize.width/4, 
    --     self.areaMap.startY * -1 + viewSize.height/2))
    scrollView:addChild( self.rootNode )

    return true
end

function ArkhamFactoryAreaListView:resetScrollViewContentSize()
    local contentSize = self.areaMap:getBoundSize()
    self.scrollView:setContentSize(contentSize)

    local viewSize = self.scrollView:getViewSize()
    if contentSize.width <= viewSize.width and contentSize.height <= viewSize.height then 
        self.scrollView:setTouchEnabled(false)
        self.rootNode:setPositionX( self.areaMap.minX * -1 - (viewSize.width-contentSize.width)/2)
        self.rootNode:setPositionY( self.areaMap.minY * -1 - (viewSize.height-contentSize.height)/2)

        self.scrollView:setContentOffset(CCPoint(0,0))
        -- self.scrollView:setContentOffset(CCPoint((viewSize.width-contentSize.width-viewSize.width/4),0))
    else
        self.scrollView:setTouchEnabled(true)
        self.rootNode:setPositionX( self.areaMap.minX * -1 )
        self.rootNode:setPositionY( self.areaMap.minY * -1 )

        if contentSize.height <=  viewSize.height then 
            self.scrollView:setContentOffset(CCPoint(0,0))
        else
            self.scrollView:setContentOffset(CCPoint(0, viewSize.height-contentSize.height))
        end
    end
end

--[[********************************************************************************************
* areaUnLock -- 解锁区域                                                                       *
*                                                                                             *
* PARMA:                                                                                      *
*       areaId : 区域id                                                                        *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaListView:areaUnLock(areaId)
    self.areaMap:areaUnLock(areaId)
    self:resetScrollViewContentSize()
end

--[[********************************************************************************************
* onEnter -- onEnter生命周期                                                                    *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaListView:onEnter()
    if self.areaMap ~= nil then 
        self.areaMap:reDraw()
        self:resetScrollViewContentSize()
    end
end

--[[********************************************************************************************
* onCleanup -- onCleanup生命周期                                                               *
*                                                                                             *
*=============================================================================================]]
function ArkhamFactoryAreaListView:onCleanup()
    gNotifierCenter:ignore(Events.OnAreaUnLock, self.areaUnLock, self)
    DataController.LuaEffectController:reqEffectInfoByKey("ARKHAM_EFFECT")
end

function ArkhamFactoryAreaListView:onHelpBtnClick(  )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	-- help_link
	FaqHelper:call("showSingleFAQ", "45335")
end

return ArkhamFactoryAreaListView