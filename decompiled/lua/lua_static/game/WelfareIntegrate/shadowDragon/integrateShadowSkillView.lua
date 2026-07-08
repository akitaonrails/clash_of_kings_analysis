local integrateShadowSkillView = class("integrateShadowSkillView", PopupBaseView)

function integrateShadowSkillView:ctor(bossId, times)
    Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowSkillView_ui"):create(self, 1)
    
    self.bossId = tostring(bossId)
    self.times = atoi(times)

    self:initView()
end

function integrateShadowSkillView:initView()
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", self.bossId, "name")
    local skillTab = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", self.bossId, "skill")
    local xmlData = CCCommonUtilsForLua:getGroupByKey(skillTab)

    self.ui.m_text1:setString(getLang(name))
    registerTouchHandler(self)

    local skills = {}
    for _, data in ipairs4ScatteredT(xmlData) do
        if self.times >= atoi(data.para1) then
            table.insert(skills, data)
        else
            table.insert(skills, {
                    ["unlock"] = atoi(data.para1), 
                    ["unlockDec"] = data.unlockDec,
                    ["name"] = data.name,
                    ["icon"] = data.icon
                })
            break
        end
    end

    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(scrollView)

    local contentNode = cc.Node:create()
    local margin = 10
    local cellW = 550
    local cellH = 180
    local count = table.getn(skills)
    local height = count * (cellH + margin)

    for i = 1, count do
        local data = skills[i]
        local desc = ""
        local skillName = getLang(data.name)
        local iconName =  data.icon..".png"
        local titleColor = cc.c3b(182, 158, 119)

        if data.unlock then
            -- 未解锁时仅展示倒计时提示
            desc = getLang(data.unlockDec, data.unlock - self.times)
            --titleColor = cc.c3b(150, 150, 150)
        else
            local paras = splitString(data.para2, "|")
            desc = getLang(data.desc, unpack(paras))
            
        end

        local yTop = height - (i - 1) * (cellH + margin)

        local bg = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xingxi-toumingdu45%.png")
        bg:setContentSize(cc.size(cellW, cellH))
        bg:setAnchorPoint(ccp(0, 1))
        bg:setPosition(ccp(0, yTop))
        bg:setOpacity(150)
        contentNode:addChild(bg)

        if iconName ~= "" then
            local icon = CCLoadSprite:call("createSprite", iconName)
            if icon then
                icon:setScale(0.72)
                icon:setAnchorPoint(ccp(0, 1))
                icon:setPosition(ccp(22, yTop - 10))
                contentNode:addChild(icon)
            end
        end

        local nameText = cc.Label:createWithSystemFont(skillName, "Helvetica", 20, cc.size(0, 0))
        nameText:setColor(titleColor)
        nameText:setAnchorPoint(ccp(0, 1))
        nameText:setPosition(ccp(90, yTop - 10))
        contentNode:addChild(nameText)

        local descText = cc.Label:createWithSystemFont(desc, "Helvetica", 18, cc.size(440, 0))
        descText:setColor(cc.c3b(188, 188, 188))
        descText:setAnchorPoint(ccp(0, 1))
        descText:setPosition(ccp(90, yTop - 42))
        contentNode:addChild(descText)
    end

    scrollView:addChild(contentNode)
    if height <= viewSize.height then scrollView:setTouchEnabled(false) end
    scrollView:setContentSize(CCSize(viewSize.width, height))
    scrollView:setContentOffset(ccp(0, viewSize.height - height))
end

function integrateShadowSkillView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    
    return false
end

function integrateShadowSkillView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call("closeSelf")
end 

function integrateShadowSkillView:onClickConfirm()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call("closeSelf")
end

function integrateShadowSkillView:onCloseButtonClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removePopupView", self)
end

return integrateShadowSkillView