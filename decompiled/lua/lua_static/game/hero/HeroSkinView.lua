local HeroSkinView = class("HeroSkinView", PopupBaseView)

function HeroSkinView:create(heroId)
    local view = HeroSkinView.new(heroId)
    Drequire("game.hero.HeroSkinView_ui"):create(view, 0)
    view:initView()
    return view
end

function HeroSkinView:ctor(heroId)
    self.heroId = heroId
    local heroList = HeroManager.getHeroInfo()
    self.heroInfo = heroList[self.heroId]
    self.showSkinId = nil
    self.skinManager = require("game.hero.HeroSkinManager").getInstance()
end

function HeroSkinView:initView()
    local clipSize = self.ui.m_showNode:getContentSize()
    self.m_clipNode = CCClipNode:call("create", clipSize.width, clipSize.height)
    self.ui.m_showNode:addChild(self.m_clipNode)
    
    CCLoadSprite:call("loadDynamicResourceByName", string.format("hero_skin_%s", self.heroId))

    self:refreshView()

    local arcBg = CCLoadSprite:createSprite("arcdlg.png")
    arcBg:setPosition(clipSize.width / 2, clipSize.height / 2)
    arcBg:setScale(9.0, 6.0)
    self.m_clipNode:addChild(arcBg)

    --剩余时间
    self.ui.m_remainNode:setVisible(false)
    self.ui.m_labelTitle:setString(getLang("176617"))

    self:call("setViewSwallowTouch", true)
    --【Awen】设置提示状态
    self.skinManager:setSkinHint(self.heroId, false)
end

function HeroSkinView:removeWaitInterface()
    if self.m_waitInterface then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
end

function HeroSkinView:showWhichSkin()
    local idx = 0
    local skinId = self.skinManager:getEquipSkin(self.heroId)
    if skinId then
        for i, v in ipairs(self.sourceData) do
           if i > 1 and v.id == skinId then
                idx = i - 1
                break
           end
        end
    end

    if #self.sourceData > 0 then
        local classCell = self.ui.m_listView:cellAtIndex(idx)
        self:tableCellTouched(self.ui.m_listView, classCell)
    end
    self:refreshSkinSkill()
end

function HeroSkinView:refreshSkinSkill(  )
    --技能
    self.ui.m_nodeSkinSkill:setVisible(false)
    self.ui.node_wear:setPositionY(self.ui.m_nodeSkinSkill:getPositionY())
    if CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_skill") then
        self.ui.node_wear:setPositionY(self.ui.m_nodeSkinSkill:getPositionY() - 155)
    end
    if self.showSkinId then
        local skill_on = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.showSkinId, "skill_on")
        local avatar_on = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.showSkinId, "avatar_on")
        local skill_icon = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.showSkinId, "skill_icon")
        if CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_skill") and "1" == skill_on and "1" == avatar_on and skill_icon then
            self.ui.m_nodeSkinSkill:setVisible(true)
            
            local spr = CCLoadSprite:call("getSF", skill_icon .. ".png")
            if spr then 
                self.ui.pic_skillIcon:setSpriteFrame(spr)
            end
            local skinId = self.skinManager:getEquipSkin(self.heroId)
            --是否生效
            self.m_skillData = self.skinManager:getEquipSkinSkill(self.showSkinId)
            if self.m_skillData and "1" == self.m_skillData.skillOn and self.showSkinId == skinId then
                self.ui.txt_skillCountDown:setVisible(true)
                CCCommonUtilsForLua:call("setSpriteGray", self.ui.pic_skillIcon, false)
                self.m_countEndTime = atoi(self.m_skillData.time_end)
                self.m_countEndTime = self.m_countEndTime > 0 and self.m_countEndTime / 1000 or self.m_countEndTime
                self:addCountDownUpdater(true)
            else
                self.ui.txt_skillCountDown:setVisible(false)
                CCCommonUtilsForLua:call("setSpriteGray", self.ui.pic_skillIcon, true)
            end 
        end
    end
end

function HeroSkinView:refreshView()
    self:removeWaitInterface()

    local function select(cell)
        --wtf 刷新的时候重新赋值
        local skinId = self.showSkinId or "-1"
        if skinId == cell:getSkinId() then
            self.lastCell = cell
            return true
        else
            return false
        end
    end

    local skinList = self.skinManager:getHeroSkinList(self.heroId)
    self.sourceData = { 
        {
            ["id"] = -1,
            ["select"] = select,
            ["isClassic"] = true,
            ["hero_id"] = self.heroId,
        }  
    }

    for k, v in ipairs(skinList) do
        v.select = select
        table.insert(self.sourceData, v)
    end

    local originOffset 
    if self.tableViewInit then
        originOffset = self.ui.m_listView:getContentOffset()
    end
    self.ui:setTableViewDataSource("m_listView", self.sourceData)
    if originOffset then
        self.ui.m_listView:setContentOffset(originOffset)
    end
    self.tableViewInit = true
    self:showWhichSkin()
end

function HeroSkinView:updateClassic()
    --英雄半身像
    self.ui.img_heroBody:removeAllChildren()
    local winSize = cc.Director:getInstance():getIFWinSize()
    if CCCommonUtilsForLua:isIosAndroidPad() then
        winSize = cc.size(640, 852)
    end

    local spriteHero = HeroManager.createHeroBody(self.heroId, winSize.height, true, true)
    spriteHero:setAnchorPoint(0.5, 0.5)
    spriteHero:setOpacity(120)
    spriteHero:runAction(cc.FadeIn:create(0.3))
    spriteHero:setPositionX((- 1) * winSize.width)
    self.ui.img_heroBody:addChild(spriteHero)
    self.ui.img_heroBody:setPositionX(winSize.width / 2 * 3)
    --英雄形象
    self.ui.img_heroBg:removeAllChildren()
    self.ui.m_heroBgNode:removeAllChildren()

    local winSize = self.ui.m_bgNode:getContentSize()
    if self.heroInfo.bg_pic and self.heroInfo.bg_pic ~= "" then
        local heroPicBg = self.heroInfo.bg_pic..".png"
        local pf = HeroManager.getHeroBgFrame(heroPicBg)
        if pf then
            local picBg = cc.Sprite:createWithSpriteFrame(pf)
            self.ui.m_heroBgNode:addChild(picBg)
            local picSize = picBg:getContentSize()
            local scale = math.max(winSize.width / picSize.width, winSize.height / picSize.height)
            picBg:setScale(scale)
        end
    end

    local heroHeadBg = "BG_yingxiongdise_type_"..self.heroInfo.type..".png"
    local spriteBg = CCLoadSprite:call("createScale9Sprite", heroHeadBg)
    if spriteBg then
        local bgSize = spriteBg:getContentSize()
        spriteBg:setScaleX(winSize.width / bgSize.width)
        spriteBg:setScaleY(winSize.height / bgSize.height)
        self.ui.img_heroBg:addChild(spriteBg)
    end
end

function HeroSkinView:updateSkin(skinData)
    self.ui.img_heroBody:removeAllChildren()
    self.ui.img_heroBg:removeAllChildren()
    self.ui.m_heroBgNode:removeAllChildren()

    local bg = string.format("%s.png", skinData.heroBg or "")
    local hero = string.format("%s.png", skinData.hero or "")
    if skinData.hero_spine and skinData.hero_spine ~= "" then
        local spine = splitString(skinData.hero_spine, "|")
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local skin_json = rootPath..tostring(spine[1])..".json"
        local skin_file = rootPath..tostring(spine[2])..".atlas"
        local marginx = atoi(spine[3])
        local marginy = atoi(spine[4])
        local scale = spine[5] and atoi(spine[5]) or 1
        if cc.FileUtils:getInstance():isFileExist(skin_json) then
            local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if animationObj then
                animationObj:setAnimation(0, "animation", true)
                animationObj:setContentSize(cc.size(640, 1136))
                animationObj:setScale(scale)
                spriteHero = animationObj
                spriteHero:setPosition(marginx, marginy)
                spriteHero:setAnchorPoint(ccp(0.5, 0.5))
                spriteHero:ignoreAnchorPointForPosition(false)
                self.ui.img_heroBody:addChild(spriteHero)
                self.ui.img_heroBody:setPositionX(320)
            end
        end
    end
    
    if self.ui.img_heroBody:getChildrenCount() == 0 then
        local heroSprName = SpecialDynamicResController:call("getInstance"):call("getSpecialImage", skinData.hero)..".png"
        local spriteHero = CCLoadSprite:createSprite(heroSprName)
        spriteHero:setOpacity(120)
        spriteHero:runAction(cc.FadeIn:create(0.3))
        self.ui.img_heroBody:addChild(spriteHero)
        self.ui.img_heroBody:setPositionX(320)
    end

    local picBg = CCLoadSprite:call("createScale9Sprite", bg)
    self.ui.m_heroBgNode:addChild(picBg)


    local tblQuad = {}
    local quad = splitString(skinData.quad, "|")
    local quadPos = splitString(skinData.quadPos, "|")
    if #quad == #quadPos then
        for index = 1, #quad do
            local pslot = splitString(quadPos[index], ",")
            if #pslot == 2 then
                table.insert(tblQuad, {
                    name = quad[index],
                    pos = ccp(atoi(pslot[1]), atoi(pslot[2]))
                })
            end
        end
    end
    local skinPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/hero_skin_particle/"
    for _, value in ipairs(tblQuad) do
        local par = ParticleController:call("createParticleForLua", skinPath .. value.name)
        par:setContentSize(cc.size(600, 600))
        par:setPosition(value.pos)
        self.ui.img_heroBody:addChild(par)
    end
end

function HeroSkinView:tableCellTouched(tab, cell)
    if self.m_waitInterface then return end
    if cell then
        local isClassic = cell:isClassicSkin()
        local itemId = cell:getItemId()

        if itemId ~= AvatarType_HeroSkin then
            local ainfo = AvatarController:call("getAvatarInfoByGoodsId", itemId)
			if not ainfo then 
				return
            end

            local avatarType = ainfo:call("getAvatarType")
            if avatarType ~= AvatarType_HeroSkin then
                return
            end

            if ainfo:call("isResOk") == false then
                -- E100091=领主大人，资源下载中，请稍后尝试操作。
                -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"), 3, 0, true)
            end
        end
    
        if isClassic then
            self.ui.m_skinName:setString(getLang("101474"))
            self.showSkinId = nil
            self.lastShowSkinId = nil

            if self.skinManager:hasEquipSkin(self.heroId) then
                dump("self.skinManager:hasEquipSkin")
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_skinBtn, getLang("176619"))
                self.ui.m_skinBtn:setEnabled(true)
            else
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_skinBtn, getLang("176620"))
                self.ui.m_skinBtn:setEnabled(false)
            end

            self:removeBtnParticle()
            self:updateClassic()
        else
            local skinName = cell:getSkinName()
            self.ui.m_skinName:setString(getLang(skinName))
    
            self.showSkinId = cell:getSkinId()
            local skinMap = self.skinManager:getHeroSkinMap(self.heroId)
            local skinData = skinMap[self.showSkinId]
            dump(skinData, "skinData")
            if atoi(skinData.state) == HeroSkinState.UnActive then
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_skinBtn, getLang("160299"))    --160299=激活
                self.ui.m_skinBtn:setEnabled(true)
                self:addBtnParticle()
            elseif atoi(skinData.state) == HeroSkinState.Free then
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_skinBtn, getLang("176619"))    --176619=穿戴
                self.ui.m_skinBtn:setEnabled(true)
                self:removeBtnParticle()
            elseif atoi(skinData.state) == HeroSkinState.EquipOn then
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_skinBtn, getLang("176620"))    --176620=穿戴中
                self.ui.m_skinBtn:setEnabled(false)
                self:removeBtnParticle()
            end

            if self.showSkinId == self.lastShowSkinId then
                return
            end
            self.lastShowSkinId = self.showSkinId

            local skinData = cell:getSkinData()
            self:updateSkin(skinData)
        end
        self:onEnterFrame()

        if self.lastCell then self.lastCell:unSelect() end
        cell:select()
        self.lastCell = cell

        if not self.virtualWorld then
            local arr = CCArray:create()
            arr:addObject(CCInteger:create(atoi(itemId)))
            self.virtualWorld = VirtualWorld:call("createForLua", arr)
            self.virtualWorld:setPosition(0, -430)
            self.m_clipNode:addChild(self.virtualWorld)
        else
            CCSafeNotificationCenter:call("postNotification", "MSG_TMP_SKIN_CHANGE", CCString:create(tostring(itemId)))
        end

        self:refreshSkinSkill()
    end
end

function HeroSkinView:addBtnParticle()
    self.ui.m_particleNode:removeAllChildren()

    for index = 1, 2 do
        local pName = string.format("QueueGlow_%d", index)
        local particle = ParticleController:call("createParticle", pName)
        self.ui.m_particleNode:addChild(particle)
    end
end

function HeroSkinView:removeBtnParticle()
    self.ui.m_particleNode:removeAllChildren()
end

function HeroSkinView:onEnterFrame(dt)
    if self.showSkinId then
        local skinMap = self.skinManager:getHeroSkinMap(self.heroId)
        local skinData = skinMap[self.showSkinId]
        if skinData then
            if atoi(skinData.endTime) > 0 then
                local nowTime = GlobalData:call("getTimeStamp")
                local remain = atoi(skinData.endTime) - nowTime
                if remain > 0 then
                    self.ui.m_remainNode:setVisible(true)
                    self.ui.m_remainTimeTxt:setString(getLang("164537", format_time(remain)))
                end
            elseif atoi(skinData.endTime) < 0 then
                self.ui.m_remainNode:setVisible(true)
                self.ui.m_remainTimeTxt:setString(getLang("101502"))
            else
                self.ui.m_remainNode:setVisible(false)
            end
        end
    else
        self.ui.m_remainTimeTxt:setString(getLang("101502"))
        self.ui.m_remainNode:setVisible(true)
    end

    local skinId = self.skinManager:getEquipSkin(self.heroId)
    if self.showSkinId == skinId then
        self.ui.m_timeBgNode:setScaleY(2.0)
        self.ui.m_statusTxt:setString(getLang("176620"))
    else
        self.ui.m_timeBgNode:setScaleY(1.0)
        self.ui.m_statusTxt:setString("")
    end
    
    self.skinManager:updateHeroSkinMap(self.heroId)
end

function HeroSkinView:onEnter()
    self:onEnterFrame()
    UIComponent:call("showPopupView", 1)
    local function update(dt) self:onEnterFrame(dt) end
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 1.0, false)

    local function callback1() self:refreshView() end
    local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "HeroSkinView:refreshView")
    
    local function callback2() self:removeWaitInterface() end
    local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "HeroSkinView:removeWaitInterface")
end

function HeroSkinView:onExit()
    cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
    CCSafeNotificationCenter:unregisterScriptObserver(self, "HeroSkinView:refreshView")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "HeroSkinView:removeWaitInterface")
    self:addCountDownUpdater(false)
end

function HeroSkinView:onSkinBtnClick()
    if self.showSkinId then
        local skinMap = self.skinManager:getHeroSkinMap(self.heroId)
        local skinData = skinMap[self.showSkinId]
        if atoi(skinData.state) == HeroSkinState.UnActive then
            local items = self.skinManager:getActiveItems(self.showSkinId)
            if #items > 0 then
                local view = Drequire("game.CommonPopup.CommonUseItemView"):create(items)
                PopupViewController:addPopupView(view)
            else
                local itemId = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.showSkinId, "get_item_id")
                local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		        PopupViewController:addPopupView(ItemGetMethodView:create(atoi(itemId))) 
            end
        elseif atoi(skinData.state) == HeroSkinState.Free then
            self.skinManager:equipSkin(self.heroId, self.showSkinId)
            self.m_waitInterface = GameController:call("showWaitInterface1", self.ui.m_skinBtn)
        end
    else
        self.skinManager:equipSkin(self.heroId, "-1")
        self.m_waitInterface = GameController:call("showWaitInterface1", self.ui.m_skinBtn)
    end
end

function HeroSkinView:onHeroSkinSkillClick()
    local tbl = {}
    local skinId = self.skinManager:getEquipSkin(self.heroId)
    local activeDialog = getLang("137781")-- 137781=未激活
    --是否生效
    if self.m_skillData and "1" == self.m_skillData.skillOn and self.showSkinId == skinId then
        activeDialog = getLang("130088")-- 130088=已激活
    end
    local content = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.showSkinId, "description_skill")
    local param = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.showSkinId, "description_para")
    local title = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.showSkinId, "skill_dialog_id")
    local paras = splitString(param, ";")
    tbl["content"] = getLang(content, paras[1], paras[2], paras[3], paras[4], paras[5])
    tbl["title"] = getLang(title) .. "(" .. activeDialog .. ")"


    local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    PopupViewController:addPopupView(view)
end

function HeroSkinView:addCountDownUpdater(flag)
    Dprint("addCountDownUpdater ", flag, self.m_countEndTime)
    if self.m_entryCountDownId then 
        self:getScheduler():unscheduleScriptEntry(self.m_entryCountDownId)
        self.m_entryCountDownId = nil
    end
    if not flag then
        self.m_countEndTime = 0
    end
    local difTime = self.m_countEndTime - getTimeStamp()
    if difTime > 0 then -- 倒计时
        self.m_entryCountDownId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateCountDown(dt) end, 1.0, false)
    end
    self:updateCountDown(0)
end

function HeroSkinView:updateCountDown( dt )
    --永久生效
    if self.m_countEndTime == -1 then
        self.ui.txt_skillCountDown:setVisible(false)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.pic_skillIcon, false)
    else
        local difTime = self.m_countEndTime - getTimeStamp()
        Dprint("updateCountDown difTime", difTime ,format_time(difTime))
        if difTime > 0 then -- 倒计时
            self.ui.txt_skillCountDown:setVisible(true)
            self.ui.txt_skillCountDown:setString(format_time(difTime))
        else
            self.ui.txt_skillCountDown:setVisible(false)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.pic_skillIcon, true)
        end
    end
end

return HeroSkinView