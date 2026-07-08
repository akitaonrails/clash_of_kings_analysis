--[[
    一键切换领主&英雄列表
]] 

local QuickEquipmentHeroListView = class("QuickEquipmentHeroListView",
    function()
        return PopupBaseView:create()
    end
)
QuickEquipmentHeroListView.__index = QuickEquipmentHeroListView
local HeroManager = require("game.hero.HeroManager")
-------------------------------------------- QucikEquipmentCell Start --------------------------------------------
local QucikEquipmentHeroCell = class("QucikEquipmentHeroCell", function()
    return cc.Layer:create()
end)
local QucikEquipmentHeroCellSize = CCSize(640, 320)
function QucikEquipmentHeroCell:ctor(param, touchArea)
    --初始化界面
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""

    ccbiURL = "QuickEquipHeroHeadCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        Dprint("ActivityBankView loadccb error")
        return false
    end
    self:setContentSize(cc.size(200, 320))
    self:addChild(nodeccb)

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
    self:setSwallowsTouches(false)
    self:registerScriptTouchHandler(onTouch)

    self.m_touchArea = touchArea
    self.heroInfo = param.itemData
    self:refresh(param)
    return self
end

function QucikEquipmentHeroCell:refresh(param)
    self.m_stateLabel:setString("hahahah")
    self.m_lock:setVisible(false)
    self.m_capture:setVisible(false)
    self.m_getNode:setVisible(false)

    self.m_stateLabel:setAnchorPoint(cc.p(0, 0.5))
    self.m_stateLabel:setPositionX(70)

    if self.heroInfo.type == 0 then
        -- 主角
        local m_info = GlobalData:call("shared"):getProperty("playerInfo")
        local picSize = 120
        
        local pic = CCLoadSprite:createSprite(m_info:call("getPic"), CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
        if (pic) then
            self.m_picNode:addChild(pic)
            pic:setScale((picSize + 20)/pic:getContentSize().width)
            pic:setPosition(cc.p(0, picSize/2))
        end

        local level = m_info:getProperty("level")
        self.m_lvLabel:setString("Lv"..level)
        self.m_stateLabel:setString(m_info:getProperty("name"))

    else
        local hero = self.heroInfo.hero
        local spr = HeroManager.createHeroHead(hero.id)
        spr:setScale(1.2)
        self.m_picNode:addChild(spr)

        self.m_lvLabel:setString("Lv".. hero.level)
        self.m_stateLabel:setString(getLang(hero.name))
    end
end

function QucikEquipmentHeroCell:onTouchBegan(x, y)
    self.touchType = nil
    if touchInside(self.m_touchNode, x, y) and touchInside(self.m_touchArea, x, y) then
        self.touchType = 1
        return true
    end
end

function QucikEquipmentHeroCell:onTouchMoved(x, y)

end

function QucikEquipmentHeroCell:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.m_touchNode, x, y) then
        -- 点击具体形象
        -- dump(self.heroInfo, " QucikEquipmentHeroCell touch hero item is: ")
        local view = Drequire("game.QuickEquipment.QuickEquipmentDetailView"):create(self.heroInfo)
        PopupViewController:addPopupInView(view)
    end

end

-------------------------------------------- QucikEquipmentCell End --------------------------------------------

function QuickEquipmentHeroListView:create(index)
	local view = QuickEquipmentHeroListView.new()
	if view:initView(index) == false then
		return nil
	end
  	return view
end

function QuickEquipmentHeroListView:initView(index)
    if self:init(true) == false then
		dump("QuickEquipmentHeroListView init error")
    	return false
	end
    
	self:setHDPanelFlag(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 310, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = "QuickEquipmentMainView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("QuickEquipmentHeroListView loadccb Lua_GoldAdCommonCell error")
        return false
    end
    local realSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(realSize)
    self:addChild(nodeccb)

	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    registerNodeEventHandler(self)

    if self.m_bIsPad then
        nodeccb:setScale(2.4)
        nodeccb:setPosition((realSize.width-640)*0.5, (realSize.height-852)*0.5)
    else
        local extH = self:getExtendHeight()
        nodeccb:setPositionY(extH)

        local size = self.m_infoList:getContentSize()
        self.m_infoList:setContentSize(cc.size(size.width, size.height + extH))
    end

    if CCCommonUtilsForLua:isFunOpenByKey("quick_equip_optimize") then
        QuickEquipmentController.getInstance():initEquipDataV2()
    end
    QuickEquipmentController.getInstance():setCurIndex(index)
    self.m_index = index

    local bgPic = "hero_bg_1.png"
    local cf = CCLoadSprite:call("getSF",bgPic)
    if cf ~= nil then
        local spr = CCLoadSprite:call("createSprite", bgPic)
        spr:setAnchorPoint(cc.p(0.5, 1))
        spr:setScale(2.0)
        self.m_contentNode:addChild(spr, -1)
    end

    self.m_descLabel:setString(getLang("9401040"))
    return true
end

function QuickEquipmentHeroListView:onEnter()
    self:setTitleName(getLang("9401043"))
    registerScriptObserver(self, self.getDataBack, MsgGetQuickEquipmentInfo)  -- 获取数据更新
    self:initScrollView()
end

function QuickEquipmentHeroListView:onExit()
    unregisterScriptObserver(self, MsgGetQuickEquipmentInfo)
end

function QuickEquipmentHeroListView:initScrollView()
    -- 基本信息描述滑动
    local scrollView = cc.ScrollView:create()
    local viewSize = self.m_infoList:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.m_infoList:removeAllChildren()
    self.m_infoList:addChild(scrollView)
    self.m_scrollView = scrollView

    self:getDataBack()
    -- self:refreshView()
end

function QuickEquipmentHeroListView:getDataBack()
    self.heroList = QuickEquipmentController.getInstance():getHeroList()
    
    local container = self.m_scrollView:getContainer()
    container:removeAllChildren()

    local viewSize = self.m_infoList:getContentSize()
    local maxNum = 3
    local height = 0

    
    for key = #self.heroList, 1, -1 do
        local node = QucikEquipmentHeroCell.new({itemData = self.heroList[key]}, self.m_infoList)
        self.m_scrollView:addChild(node)

        local nums = (key-1)% maxNum
        node:setPosition(cc.p(20+(nums)*200, height))
        if nums == 0 then
            -- 添加底框
            local bg = CCLoadSprite:call("createSprite","KIng_picture_05.png")
            container:addChild(bg, -1)
            bg:setAnchorPoint(cc.p(0, 0))
            bg:setPosition(cc.p(0, height))
            local bg = CCLoadSprite:call("createSprite","KIng_picture_05.png")
            container:addChild(bg, -1)
            bg:setAnchorPoint(cc.p(0, 0))
            bg:setPosition(cc.p(320, height))
            bg:setFlipX(true)

            height = height + QucikEquipmentHeroCellSize.height
        end
    end

    self.m_scrollView:setContentSize(cc.size(viewSize.width, height))
    if height > viewSize.height then
        self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - height))
    else
        self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - height))
        self.m_scrollView:setTouchEnabled(false)
    end
end

function QuickEquipmentHeroListView:onTouchBegan(x, y)
    return true
end

function QuickEquipmentHeroListView:onTouchMoved(x, y)

end

function QuickEquipmentHeroListView:onTouchEnded(x, y)

end

return QuickEquipmentHeroListView

