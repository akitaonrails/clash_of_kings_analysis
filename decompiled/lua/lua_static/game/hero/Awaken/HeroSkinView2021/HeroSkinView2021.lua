
local HeroSkinView2021 = class("HeroSkinView2021", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function HeroSkinView2021:create(heroId)
    local view = HeroSkinView2021.new(heroId)
    view:initView()
    return view
end

function HeroSkinView2021:ctor(heroId)
    utils.getExtendClass( "Template_ui" ):create(self,"HeroSkinView2021.ccbi",0,nil,true,{"onMarchSkinBtnClick", "onHeroSkinSkillClick", "onClickBtnEffect"})

    TableViewSmoker:createView(self.ui, "m_listView", "game.hero.Awaken.HeroSkinView2021.HeroSkinCell2021", cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 3, "HeroSkinCell2021")
    self.heroId = heroId
    local heroList = HeroManager.getHeroInfo()
    self.heroInfo = heroList[self.heroId]
    self.skinManager = require("game.hero.HeroSkinManager").getInstance()
end

function HeroSkinView2021:onEnter()
    self:setTitleName(getLang("176617"))    --176617=英雄时装
    CCLoadSprite:call("loadDynamicResourceByName", "HeroAwake_face")
    local function callback1() self:refreshView() end
    local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "HeroSkinView:refreshView")
    
    local function callback2() self:removeWaitInterface() end
    local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "HeroSkinView:removeWaitInterface")
    
end

function HeroSkinView2021:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "HeroSkinView:refreshView")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "HeroSkinView:removeWaitInterface")
    self:addCountDownUpdater(false)
end


function HeroSkinView2021:initView()
    CCLoadSprite:call("loadDynamicResourceByName", string.format("hero_skin_%s", self.heroId))
    self:call("setViewSwallowTouch", true)
    self.skinManager:setSkinHint(self.heroId, false)
    self:refreshView()
    return true
end


function HeroSkinView2021:removeWaitInterface()
    if self.m_waitInterface then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
end


function HeroSkinView2021:refreshView()
    self:removeWaitInterface()
    local function select(cell)
        local skinId = self.showSkinId or "-1"
        if skinId == cell:getSkinId() then
            self.lastCell = cell
            return true
        else 
            return false
        end
    end

    local function onCellBtnCallBack(cell, btnName)
        local _skinId = cell:getSkinId()
        if "cellTouch" == btnName then
            self:tableCellTouched(self.ui.m_listView, cell)
        elseif "btn_chuandai" == btnName then
            
        end
    end

    local skinList = self.skinManager:getHeroSkinList(self.heroId)
    self.sourceData = {
        {
            ["id"] = -1,
            ["select"] = select,
            ["onCellBtnCallBack"] = onCellBtnCallBack,            
            ["isClassic"] = true,
            ["hero_id"] = self.heroId,
            ["order"] = "10",
        }
    }

    for k, v in ipairs(skinList) do
        v.select = select
        v.onCellBtnCallBack = onCellBtnCallBack
        table.insert(self.sourceData, v)
    end

    table.sort(self.sourceData, function (a, b)
        return atoi(a.order) > atoi(b.order)
    end)

    self:setTableViewDataSource("m_listView", self.sourceData)

    if #self.sourceData < 3 then
        local x = 0
        if #self.sourceData == 1 then
            x = 220
        elseif #self.sourceData == 2 then
            x = 120
        else
            x = 0
        end
        self.ui.m_listView:setPositionX(x)
    else
        local originOffset 
        if self.tableViewInit then
            originOffset = self.ui.m_listView:getContentOffset()
        end        
        if originOffset then
            self.ui.m_listView:setContentOffset(originOffset)
        end
    end

    self.tableViewInit = true
    self:showWhichSkin()
end

function HeroSkinView2021:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function HeroSkinView2021:showWhichSkin()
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

    local cell = self.ui.m_listView:cellAtIndex(idx)
    self:tableCellTouched(self.ui.m_listView, cell)
    -- self:refreshSkinSkill()
end


function HeroSkinView2021:tableCellTouched(tab, cell)
    if not cell then
        return 
    end

    if self.lastCell then self.lastCell:unSelect() end
    cell:select()
    self.lastCell = cell

    local _isClassic = cell:isClassicSkin()  
    
    
    if _isClassic then
        self.showSkinId = nil
        self.lastShowSkinId = nil
        self:updateClassic()
    else
        self.showSkinId = cell:getSkinId()
        local skinData = cell:getSkinData()
        self:updateSkin(skinData)
    end

    -- 行军队列
    self.ui.m_marchSkinNode:setVisible(false)
    local itemId = cell:getItemId()

    local can_march = CCCommonUtilsForLua:call("getParamByGroupAndKey", "hero_avatar_chuzheng", "get_item_id", tostring(itemId), "can_march")
    if itemId ~= AvatarType_HeroSkin then
        local ainfo = AvatarController:call("getAvatarInfoByGoodsId", itemId)
        local _bFlag = true
        if not ainfo then 
            _bFlag = false
        end

        local avatarType = ainfo:call("getAvatarType")
        if avatarType ~= AvatarType_HeroSkin then
            _bFlag = false
        end
        if can_march == "1" then
            _bFlag = false
        end
        self.ui.m_marchSkinNode:setVisible(_bFlag)
        self.ui.txt_queue:setString(getLang("102159"))
    end

    -- 皮肤技能
    self:refreshSkinSkill()

end

-- 刷新经典皮肤
function HeroSkinView2021:updateClassic()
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

function HeroSkinView2021:updateSkin(skinData)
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
                animationObj = animationObj
                animationObj:setPosition(marginx, marginy)
                animationObj:setAnchorPoint(ccp(0.5, 0.5))
                animationObj:ignoreAnchorPointForPosition(false)
                self.ui.img_heroBody:addChild(animationObj)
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
    if picBg then
        local winSize = cc.Director:getInstance():getIFWinSize()
        if CCCommonUtilsForLua:isIosAndroidPad() then
            winSize = cc.size(640, 852)
        end
        local picSize = picBg:getContentSize()
        local scale = math.max(winSize.width / picSize.width, winSize.height / picSize.height)
        picBg:setScale(scale)
        self.ui.m_heroBgNode:addChild(picBg)
    end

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
    -- skinData.quad = "yongye_huoxing" 
    -- skinData.quadPos= "-225,535"
    local skinPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/hero_skin_particle/"
    for _, value in ipairs(tblQuad) do
        local par = ParticleController:call("createParticleForLua", skinPath .. value.name)
        par:setContentSize(cc.size(600, 600))
        par:setPosition(value.pos)
        self.ui.img_heroBody:addChild(par)
    end
end


function HeroSkinView2021:refreshSkinSkill(  )
    --技能
    self.ui.m_nodeSkinSkill:setVisible(false)
    if self.showSkinId then
        local skill_on = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.showSkinId, "skill_on")
        local avatar_on = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.showSkinId, "avatar_on")
        local skill_icon = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.showSkinId, "skill_icon")
        if CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_skill") and "1" == skill_on and "1" == avatar_on and skill_icon ~= "" then
            self.ui.m_nodeSkinSkill:setVisible(true)
            
            local spr = CCLoadSprite:call("getSF", skill_icon .. ".png")
            if spr then 
                self.ui.pic_skillIcon:setSpriteFrame(spr)
            end
            local effects = HeroManager.getSkinsEffect(self.heroId)
            --是否生效
            self.m_skillData = self.skinManager:getEquipSkinSkill(self.showSkinId)
            if self.m_skillData and "1" == self.m_skillData.skillOn and effects and effects[self.showSkinId] then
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


function HeroSkinView2021:addCountDownUpdater(flag)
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

function HeroSkinView2021:updateCountDown( dt )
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

function HeroSkinView2021:onMarchSkinBtnClick()
    local skinList = self.skinManager:getHeroSkinList(self.heroId)
    local skinInfo = nil
    for k = 1, #skinList do
        if skinList[k].id == self.showSkinId then
            skinInfo = skinList[k] 
            break
        end
    end

    if not skinInfo then
        return 
    end

    local skinName = skinInfo.dialog_id
    local slots = splitString(skinInfo.status_id, ";")
    local statusId = slots[#slots]
    local itemId = atoi(CCCommonUtilsForLua:getPropByIdGroup("status", statusId, "itemId"))
    local marchView = Drequire("game.hero.Awaken.HeroSkinView2021.HeroMarchSkinView"):create(itemId, skinName)
    PopupViewController:addPopupView(marchView)
    CCSafeNotificationCenter:call("postNotification", "MSG_TMP_SKIN_CHANGE", CCString:create(tostring(itemId)))
end

function HeroSkinView2021:onHeroSkinSkillClick()
    local tbl = {}
    local effects = HeroManager.getSkinsEffect(self.heroId)
    local activeDialog
    --是否生效                                                    
    if self.m_skillData and "1" == self.m_skillData.skillOn and effects and effects[self.showSkinId] then
        activeDialog = getLang("130088")-- 130088=已激活
    else
        activeDialog = getLang("137781")-- 137781=未激活
    end
    local content = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.showSkinId, "description_skill")
    local param = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.showSkinId, "description_para")
    local title = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", self.showSkinId, "skill_dialog_id")
    local paras = splitString(param, ";")
    -- 683685=使用永久时装后，可以获得被动属性。
    tbl["content"] = string.join("\n", getLang("683685"), getLang(content, paras[1], paras[2], paras[3], paras[4], paras[5]))
    tbl["title"] = getLang(title) .. "(" .. activeDialog .. ")"

    local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    PopupViewController:addPopupView(view)
end

function HeroSkinView2021:onClickBtnEffect()
    local effects = HeroManager.getSkinsEffect(self.heroId)
    local text = ''
    for k,v in pairs(effects or {}) do
        local content = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", k, "description_skill")
        if string.isNilOrEmpty(content) == false then
            local param = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", k, "description_para")
            local paras = splitString(param, ";")
            text = string.format("%s\n%s", text, getLang(content, paras[1], paras[2], paras[3], paras[4], paras[5]))
        end
    end
    if string.isNilOrEmpty(text) then
        text = getLang("138130") --138130=暂无记录
    end
    local view = Drequire("game.CommonPopup.CommonPopView"):create({
        title = getLang("683679"), --683679=总属性
        content = text
    })
    PopupViewController:addPopupView(view)
end

return HeroSkinView2021