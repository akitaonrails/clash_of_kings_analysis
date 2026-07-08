local integrateShadowSkillViewOld = class("integrateShadowSkillViewOld", PopupBaseView)

function integrateShadowSkillViewOld:ctor(bossId, times)
    Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowSkillViewOld_ui"):create(self, 1)
    
    self.bossId = tostring(bossId)
    self.times = atoi(times)

    self:initView()
end

function integrateShadowSkillViewOld:initView()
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
    local height = 0
    local margin = 10
    local count = table.getn(skills)

    for i = count, 1, -1 do
        local data = skills[i]
        local desc = ""
        if data.unlock then
            desc = getLang(data.unlockDec, data.unlock - self.times)
        else
            local paras = splitString(data.para2, "|")
            desc = getLang(data.desc, unpack(paras))
        end

        local text = cc.Label:createWithSystemFont(desc, "Helvetica", 22, cc.size(530, 0))
        text:setColor(cc.c3b(255, 255, 255))
        text:setAnchorPoint(ccp(0, 1))
        
        local th = text:getContentSize().height
        height = height + th + 10
        text:setPosition(15, height)

        local bg = CCLoadSprite:call("createScale9Sprite", "BG_tanchukuang02.png")
        bg:setContentSize(cc.size(560, th + 20))
        bg:setAnchorPoint(ccp(0, 1))

        height = height + 10
        bg:setPosition(ccp(0, height))
        contentNode:addChild(bg)
        contentNode:addChild(text)
    end 

    scrollView:addChild(contentNode)
    if height <= viewSize.height then scrollView:setTouchEnabled(false) end
    scrollView:setContentSize(CCSize(viewSize.width, height))
    scrollView:setContentOffset(ccp(0, viewSize.height - height))
end

function integrateShadowSkillViewOld:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    
    return false
end

function integrateShadowSkillViewOld:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call("closeSelf")
end 

function integrateShadowSkillViewOld:onClickConfirm()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call("closeSelf")
end

return integrateShadowSkillViewOld