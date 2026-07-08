local integrateCiviDetailNode = class("integrateCiviDetailNode", cc.Layer)

function integrateCiviDetailNode:ctor(size, title, sData)
    self.size = size
    self.title = title
    self.srcData = sData or {}
    
    self:setContentSize(self.size)
    self:initNode()
    registerNodeEventHandler(self)
end

function integrateCiviDetailNode:initNode()
    local scale9 = CCLoadSprite:call('createScale9Sprite', 'BTN_guanbi.png')
    local btn = CCControlButton:create(scale9)

    local function callback() self:removeFromParent() end
    btn:addHandleOfControlEvent(callback, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    btn:setPosition(self.size.width - 18 , self.size.height - 18)
    btn:setPreferredSize(cc.size(77, 77))
    btn:setScale(0.8)
    self:addChild(btn)

    --main title
    local title = cc.Label:createWithSystemFont(self.title, "Helvetica", 26, cc.size(0, 0))
    title:setPosition(self.size.width / 2, self.size.height - 18)
    self:addChild(title)

    local viewSize = cc.size(self.size.width, self.size.height - 58)
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(0, 0)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    
    --bg
    local bg = CCLoadSprite:call('createScale9Sprite', 'BG_tanchukuang02.png')
    bg:setPreferredSize(cc.size(viewSize.width - 56, self.size.height - 30))
    bg:ignoreAnchorPointForPosition(true)
    bg:setPosition(28, -18)
    self:addChild(bg)
    self:addChild(scrollView)

    --content
    local height = 0
    local contentNode = cc.Node:create()

    if self.srcData.sciences then
        local function reverse(a, b) return atoi(b) < atoi(a) end
        for typeId, sciences in ipairs4ScatteredT(self.srcData.sciences, reverse) do
            for index = #sciences, 1, -1 do
                local data = sciences[index]
                local name = CCCommonUtilsForLua:getPropByIdGroup("scienceRace", data.scienceRaceId, "name") 
                local nameTxt = cc.Label:createWithSystemFont(getLang(name), "Helvetica", 18, cc.size(428, 0))
                nameTxt:setPosition(58, height + 11)
                nameTxt:setAnchorPoint(ccp(0, 0.5))
                nameTxt:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
                nameTxt:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
                -- nameTxt:setColor(cc.c3b(84, 55, 0))
                contentNode:addChild(nameTxt)

                local numTxt = cc.Label:createWithSystemFont(data.level, "Helvetica", 18, cc.size(428, 0))
                numTxt:setPosition(480, height + 11)
                numTxt:setAnchorPoint(ccp(0.5, 0.5))
                numTxt:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
                numTxt:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
                -- numTxt:setColor(cc.c3b(84, 55, 0))
                contentNode:addChild(numTxt)

                height = height + 28
            end
            
            height = height + 8

            local subTitle1 = cc.Label:createWithSystemFont(getLang("380021"), "Helvetica", 20, cc.size(428, 0))
            subTitle1:setPosition(58, height + 11)
            subTitle1:setAnchorPoint(ccp(0, 0.5))
            subTitle1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
            subTitle1:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
            contentNode:addChild(subTitle1)

            local subTitle2 = cc.Label:createWithSystemFont(getLang("102203"), "Helvetica", 20, cc.size(428, 0))
            subTitle2:setPosition(480, height + 11)
            subTitle2:setAnchorPoint(ccp(0.5, 0.5))
            subTitle2:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
            subTitle2:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
            contentNode:addChild(subTitle2)

            height = height + 48

            
            local icon = CCCommonUtilsForLua:getPropByIdGroup("scienceRaceType", typeId, "icon")
            local sp = CCLoadSprite:createSprite(icon .. ".png")
            sp:setPosition(50, height + 15)
            sp:setAnchorPoint(ccp(0, 0.5))
            CCCommonUtilsForLua:setSpriteMaxSize(sp, 58)
            contentNode:addChild(sp)
            
            local name = CCCommonUtilsForLua:getPropByIdGroup("scienceRaceType", typeId, "name")
            local title = cc.Label:createWithSystemFont(getLang(name), "Helvetica", 24, cc.size(428, 0))
            title:setPosition(108, height + 11)
            title:setAnchorPoint(ccp(0, 0.5))
            title:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
            title:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
            contentNode:addChild(title)

            height = height + 68
        end
    else
        local tip = cc.Label:createWithSystemFont(getLang("2000446"), "Helvetica", 20, cc.size(428, 0))
        tip:setPosition(58, height + 11)
        tip:setAnchorPoint(ccp(0, 0.5))
        tip:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        tip:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
        contentNode:addChild(tip)
        height = 28
    end
    
    scrollView:addChild(contentNode)
    if height <= viewSize.height then scrollView:setTouchEnabled(false) end
    scrollView:setContentSize(CCSize(viewSize.width, height))
    scrollView:setContentOffset(ccp(0, viewSize.height - height))

    self:setPositionY(-self.size.height)

    local move = cc.MoveTo:create(0.2, ccp(0, 0))
    self:runAction(move)
end

return integrateCiviDetailNode