local DragonSendGiftView_New = class("DragonSendGiftView_New", 
    function() 
        return PopupBaseView:create()
    end
)
DragonSendGiftView_New.__index = DragonSendGiftView_New

DragonSendGift_NewViewOwner = DragonSendGift_NewViewOwner or {}
ccb["DragonSendGift_NewViewOwner"] = DragonSendGift_NewViewOwner

local PROP_SPEEDUP_CELL_W = 130

function DragonSendGiftView_New:create(index)
    -- body
    MyPrint("DragonSendGiftView_New:create ", index)
    local view = DragonSendGiftView_New.new()
    view.m_infoIndex = index
    local draonInfo = DragonController:call("getInstance"):call("getDragonInfoByIndex", index)
    if not draonInfo then
        return nil
    end
    view.m_dragon = draonInfo
    Drequire("game.NewDragon.DragonSendGiftView_New_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

function DragonSendGiftView_New:initView()
    self.animationManager = ccb["DragonSendGift_NewViewOwner"]["mAnimationManager"]
    self.animationManager:runAnimationsForSequenceNamed("stop")

    -- 设置物品列表
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_nodeProp1:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(kCCScrollViewDirectionHorizontal)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.m_scrollView = scrollView
    self.ui.m_nodeProp1:addChild(scrollView)

    self.ui.m_lblTitle:setString(getLang("164328"))
    self:registerTouchFuncs()

    self:initDataList()
    self:initSliderBar()
    self:refreshEditBox()
    return true
end

function DragonSendGiftView_New:onEnter()
    -- dump("DragonSendGiftView_New:onEnter ~~~~~~~~~~~~~~~~~~~~~~")
    registerScriptObserver(self, self.refreshView, MSG_DRAGON_REFRESH_VIEW)
end

function DragonSendGiftView_New:onExit()
    -- dump("DragonSendGiftView_New:onExit ~~~~~~~~~~~~~~~~~~~~~~")
    unregisterScriptObserver(self, MSG_DRAGON_REFRESH_VIEW)
end

function DragonSendGiftView_New:onTouchBegan(x, y)
    -- dump("DragonSendGiftView_New:onTouchBegan ~~~~~~~~~~")
    self.touchType = nil
    if not touchInside(self.ui.m_sprBG, x, y) then
        self.touchType = 1
        return true
    elseif touchInside(self.ui.m_nodeProp1, x, y) then
        self.touchType = 2
        self.touch_x = x
        self.touch_y = y
        return true
    end
end

function DragonSendGiftView_New:onTouchMoved(x, y)
    -- dump("DragonSendGiftView_New:onTouchMoved ~~~~~~~~~~")
    if self.touchType == 2 and ccpSquareDistance(cc.p(self.touch_x, self.touch_y), cc.p(x, y)) > 200 then
        self.touchType = nil
    end
end

function DragonSendGiftView_New:setSelectSpritePosition()
    self.m_sprSelect:setPosition(cc.p((self.m_clickIndex-1)*PROP_SPEEDUP_CELL_W - 5, PROP_SPEEDUP_CELL_W*0.5-15))
    self:refreshEditBox()
end

function DragonSendGiftView_New:onTouchEnded(x, y)
    -- dump("DragonSendGiftView_New:onTouchEnded ~~~~~~~~~~")
    if self.touchType == 1 and not touchInside(self.ui.m_sprBG, x, y) then
        self:call("closeSelf")
    elseif self.touchType == 2 then
        local pos = self.m_scrollView:getContainer():convertToNodeSpace(cc.p(x,y))
        local index = math.ceil(pos.x / PROP_SPEEDUP_CELL_W)
        if index > 0 and index <= #self.m_Tools then
            if index ~= self.m_clickIndex then
                self.m_clickIndex = index
                self:setSelectSpritePosition()
            end
        end
    end
end

function DragonSendGiftView_New:updateTime()
    
end

local GiftCellWidth = 110
function DragonSendGiftView_New:createGiftCell(itemId, num)
    local baseNode = cc.Node:create()
    local width = GiftCellWidth
    -- 物品框
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, width, true)
    itemkuang:setTag(1)
    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    iconNode:setTag(2)
    -- iconNode:setPosition(cc.p(startX + halfItemSizeWidth, halfHeight))

    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
    nameLabel:setColor(cc.c3b(84,55,0))
    nameLabel:setPosition(cc.p(0, -20 - width*0.5))
    nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
    baseNode:addChild(nameLabel)
    nameLabel:setTag(3)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(220,195,161))
    numLabel:setPosition(cc.p(width*0.5 - 10, 20 - width*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)
    numLabel:setTag(4)

    local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
    local itemData = {
        type = 0,
        itemId = itemId,
        num = num,
    }
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, width-15, nameLabel, numLabel)

    return baseNode
end

-- 礼物数据部分显示
function DragonSendGiftView_New:initDataList()
    self.m_scrollView:getContainer():removeAllChildren()

    self.m_Tools = {}
    local gift = CCCommonUtilsForLua:call("getPropById", self.m_dragon:call("getBaseId"), "gift")
    local giftTbl = string.split(gift, "|")
    local totalIntimacy = tonumber(CCCommonUtilsForLua:call("getPropById", self.m_dragon:call("getItemId"), "friendship"))
    for i=1,#giftTbl do
        local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(giftTbl[i]))
        if toolInfo ~= nil and toolInfo:call("getCNT") > 0 then
            local canAddIntimacy = 0
            if toolInfo:getProperty("para1") ~= "" then
                canAddIntimacy = tonumber(toolInfo:getProperty("para1"))
            elseif toolInfo:getProperty("para2") ~= "" then
                canAddIntimacy = tonumber(toolInfo:getProperty("para2")) * totalIntimacy / 100
            end
            local uuid = toolInfo:call("getUuid")
            self.m_Tools[#self.m_Tools + 1] = { itemId = giftTbl[i], add = canAddIntimacy, num = toolInfo:call("getCNT"), uuid = uuid}
        end
    end
    local function sort(a,b)
        return a.add < b.add 
    end
    table.sort( self.m_Tools, sort )

    local maxWidth = 0
    for index, giftInfo in pairs(self.m_Tools) do
        local cell = self:createGiftCell(giftInfo.itemId, giftInfo.num)
        giftInfo.cell = cell
        self.m_scrollView:getContainer():addChild(cell)
        cell:setPosition(cc.p((index - 0.5)* PROP_SPEEDUP_CELL_W, PROP_SPEEDUP_CELL_W-10))
    end
    maxWidth = (#self.m_Tools) * PROP_SPEEDUP_CELL_W
    self.m_scrollView:setContentSize(cc.size(maxWidth, self.m_scrollView:getContentSize().height))
    self.m_clickIndex = self.m_clickIndex or 1
    if #self.m_Tools == 0 then
        self.m_clickIndex = -1
        self.ui.m_lblInfo:setString(getLang("164355"))
    else
        if self.m_clickIndex > #self.m_Tools then
            self.m_clickIndex = #self.m_Tools
        end
        self.ui.m_lblInfo:setString("")
    end

    local m_sprSelect = CCLoadSprite:call("createScale9Sprite", "sel_general.png")
    m_sprSelect:setInsetBottom(10)
    m_sprSelect:setInsetTop(10)
    m_sprSelect:setInsetLeft(10)
    m_sprSelect:setInsetRight(10)
    m_sprSelect:setPreferredSize(cc.size(PROP_SPEEDUP_CELL_W+10, PROP_SPEEDUP_CELL_W+10))
    m_sprSelect:setAnchorPoint(cc.p(0.5, 0.5))
    m_partileNode = cc.Node:create()
    m_sprSelect:addChild(m_partileNode)
    self.m_partileNode = m_partileNode
    m_sprSelect:setPosition(cc.p((self.m_clickIndex-1)*PROP_SPEEDUP_CELL_W - 5, PROP_SPEEDUP_CELL_W*0.5-15))
    
    local particle = ParticleController:call("createParticle", "Speedupicon_1")
    local selectSize = m_sprSelect:getContentSize()
    particle:setPosition(cc.p(selectSize.width*0.5, selectSize.height*0.5))
    m_partileNode:addChild(particle)
    self.m_scrollView:addChild(m_sprSelect)
    m_sprSelect:setZOrder(-1)
    self.m_sprSelect = m_sprSelect

    local tmp = self.m_dragon:call("getIntimacy") .."/".. self.m_dragon:call("getIntimacyTopLimit")
    -- 【awen】友好度改百分比
    if CCCommonUtilsForLua:isFunOpenByKey('dragon_friend_polish') then
        tmp = string.format('%0.1f%%', tonumber(self.m_dragon:call("getIntimacy")) * 100/tonumber(self.m_dragon:call("getIntimacyTopLimit")))
    end
    self.ui.m_descTxt:setString(getLang("164330", tmp))
end

function DragonSendGiftView_New:sliderCallBack()
    local m_chooseCount = self.m_trainSlider:call("getValueForLua") * self.m_maxCount;
    if m_chooseCount>self.m_maxCount then
        m_chooseCount = self.m_maxCount
    end
    if m_chooseCount == 0 then
        m_chooseCount = 1
    end
    m_chooseCount = math.floor(m_chooseCount)
    self.m_editBox:setText(CC_CMDITOA(m_chooseCount))
    if self.m_maxCount<=0 then
        self.m_trainSlider:setTouchEnabled(false)
    else
        self.m_trainSlider:setTouchEnabled(true)
    end
    
    self.m_chooseCount = m_chooseCount
    local intimacy = 0
    local tip = ""
    if self.m_clickIndex <= #self.m_Tools then
        -- 【awen】友好度改百分比
        if CCCommonUtilsForLua:isFunOpenByKey('dragon_friend_polish') then
            tip = getLang("164331", string.format('%0.1f%%', self.m_Tools[self.m_clickIndex].add * m_chooseCount * 100/tonumber(self.m_dragon:call("getIntimacyTopLimit"))))
        else
            tip = getLang("164331", self.m_Tools[self.m_clickIndex].add * m_chooseCount)
        end
    end
    self.ui.m_lblTimeTip:setString(tip)
end

function DragonSendGiftView_New:initSliderBar()
    local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "huadongtiao3.png")
    m_sliderBg:setInsetBottom(5)
    m_sliderBg:setInsetLeft(5)
    m_sliderBg:setInsetRight(5)
    m_sliderBg:setInsetTop(5)
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(304/2, 25))
    m_sliderBg:setContentSize(CCSize(304,18))

    local proSp = CCLoadSprite:call("createSprite", "huadongtiao4.png")
    local thuSp = CCLoadSprite:call("createSprite", "huadongtiao1.png")
    local m_trainSlider = CCSliderBar:call("createSlider", m_sliderBg, proSp, thuSp)
    m_trainSlider:setMinimumValue(0.0)
    m_trainSlider:setMaximumValue(1.0)
    m_trainSlider:call("setProgressScaleX", 300/proSp:getContentSize().width)
    m_trainSlider:setTag(1)
    m_trainSlider:call("setLimitMoveValueEx", 25)
    self.m_trainSlider = m_trainSlider
    self.ui.m_sliderContainer:addChild(m_trainSlider, 1)

    local function valueChanged(pSender)
        self:sliderCallBack()
    end
    self.m_trainSlider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)

    -- 输入框底图
    local editSize = self.ui.m_editBoxNode:getContentSize()
    local editpic = CCLoadSprite:call("createScale9Sprite", "frame_3.png")
    editpic:setContentSize(editSize)
    editpic:setInsetBottom(1)
    editpic:setInsetTop(1)
    editpic:setInsetRight(1)
    editpic:setInsetLeft(1)
    -- 输入框
    self.m_editBox = CCEditBox:create(editSize, editpic)  --输入框尺寸，背景图片
    self.m_editBox:setPosition(cc.p(editSize.width/2, editSize.height/2))
    self.m_editBox:setAnchorPoint(cc.p(0.5,0.5))
    
    self.ui.m_editBoxNode:addChild(self.m_editBox)
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE ) --输入键盘返回类型，done，send，go等
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) --输入模型，如整数类型，URL，电话号码等，会检测是否符合
    self.m_editBox:setMaxLength(12)
    self.m_editBox:setText("0")

    local function editCB (strEventName,pSender)
        if tostring(pSender) == "ended" or tostring(pSender) == "return" then
            self:boxReturn()
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("102137"))
end

function DragonSendGiftView_New:boxReturn(  )
    local numStr = self.m_editBox:getText()
    if numStr ~= "" then
        local tbl = string.split(numStr, ",")
        numStr = ""
        for _, key in pairs(tbl) do
            numStr = numStr..key
        end
    end
    local num = tonumber(numStr) or 0
    if num > self.m_maxCount then
        num = self.m_maxCount
    elseif num<0 then
        num=0
    end
    self.m_chooseCount = num
    if self.m_maxCount<=0 then
        self.m_trainSlider:call("setValueForLua", (self.m_trainSlider:getMinimumValue()))
    else
        self.m_trainSlider:call("setValueForLua", (1.0 * num / self.m_maxCount))
    end
    if self.m_maxCount<=0 then
        self.m_trainSlider:setTouchEnabled(false)
    else
        self.m_trainSlider:setTouchEnabled(true)
    end
end

function DragonSendGiftView_New:getNeedIntimacy()
    return self.m_dragon:call("getIntimacyTopLimit") - self.m_dragon:call("getIntimacy")
end

function DragonSendGiftView_New:refreshEditBox()
    if self.m_clickIndex > 0 and self.m_clickIndex <= #self.m_Tools then
        local info = self.m_Tools[self.m_clickIndex]
        self.m_maxCount = info.num or 1
        local needIntimacy = self:getNeedIntimacy()
        if needIntimacy == 0 then
            self.m_maxCount = 1
        elseif self.m_maxCount * info.add > needIntimacy then
            self.m_maxCount = math.ceil(needIntimacy / info.add)
        end

        local minVal = 1.0/self.m_maxCount
        self.m_trainSlider:setMinimumValue(minVal)
        self.m_trainSlider:setMaximumValue(1)
        self.m_trainSlider:call("setValueForLua",minVal)
    end
end

function DragonSendGiftView_New:refreshView()
    self:initDataList()
    self:refreshEditBox()
    if #self.m_Tools == 0 then
        self:call("closeSelf")
        local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        local view = ItemGetMethodView:create("210374")
        PopupViewController:call("addPopupView", view)
    end
end

function DragonSendGiftView_New:onUseClick()
    if self.m_chooseCount<=0 then
        return
    end

    if self.m_clickIndex == 0 or self.m_clickIndex > #self.m_Tools then
        return
    end
    
    local needIntimacy = self:getNeedIntimacy()
    local info = self.m_Tools[self.m_clickIndex]

    local function sureToUseTool()
        local uuid = self.m_dragon:call("getUuid")
        DragonController:call("addIntimacyByUsingTool", uuid, info.uuid, self.m_chooseCount)
    end

    local showTip =false
    if self.m_chooseCount * info.add > needIntimacy then
        YesNoDialog:show(getLang("164415"), sureToUseTool)
    else
        sureToUseTool()
    end
end

return DragonSendGiftView_New




 