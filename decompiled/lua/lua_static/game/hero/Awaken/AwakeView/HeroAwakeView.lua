--[[
    HeroAwakeView
    英雄觉醒界面
]]

local HERO_BG = {
    "BG_yingxiongpinzhibeiban_bai.png",
    "BG_yingxiongpinzhibeiban_cheng.png",
    "BG_yingxiongpinzhibeiban_lv.png",
    "BG_yingxiongpinzhibeiban_lan.png",
    "BG_yingxiongpinzhibeiban_zi.png",
    "BG_yingxiongpinzhibeiban_jin.png",
}

-- 材料图标排版位置
local MaterialPositonX = {
    {320},
    {240, 400},
    {160, 320, 480},
    {140, 260, 380, 500},
}

local HeroAwakeStateDialog = {
    [-1] = "683455", -- （未觉醒）
    [0]  = "683456", -- （觉醒完成）
    [1]  = "683457", -- （1阶完成）
    [2]  = "683458", -- （2阶完成）
}

local HeroAwakeUnFinishStateDialog = {
    [0] = "683455", -- （未觉醒）
    [1] = "683482", -- （1阶未完成）
    [2] = "683483", -- （2阶未完成）
}

local showLevelConfig = {
    [1] = {
        posArr = {ccp(0, 0)},
        size = cc.size(640, 70)
    },
    [2] = {
        posArr = {ccp(-160, 0), ccp(160, 0)},
        size = cc.size(320, 70)
    },
    [3] = {
        posArr = {ccp(-210, 0), ccp(0, 0), ccp(210, 0)},
        size = cc.size(210, 70)
    }
}

local bottomPosArr = {55, 0}

local addBottomPos = 108

local HeroManager = require("game.hero.HeroManager")

local HeroAwakeView = class("HeroAwakeView", PopupBaseView)

local viewBtnHeroIds = {
    ["53500"] = true,
    ["53512"] = true
}
function HeroAwakeView:create(heroId)
    CCLoadSprite:call("doResourceByCommonIndex", 5, true)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HeroTag_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HeroAwake_face")
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("loadDynamicResourceByName", "NightPet_face")

    local view = HeroAwakeView.new()
    Drequire("game.hero.Awaken.AwakeView.HeroAwakeView_ui"):create(view, 0)
    if view:initView(heroId) then
        return view
    end
end

function HeroAwakeView:initView(heroId)
    self.m_heroId = heroId
    local heroList = HeroManager:getHeroInfo()
    self.m_heroInfo = heroList and heroList[self.m_heroId]

    if not self.m_heroInfo then
        return false
    end

    self.m_cellBgArr        = {self.ui.m_cellBg_1,       self.ui.m_cellBg_2}
    self.m_picNodeArr       = {self.ui.m_picNode_1,      self.ui.m_picNode_2}
    self.m_lvLabelArr       = {self.ui.m_lvLabel_1,      self.ui.m_lvLabel_2}
    self.m_nodeStarArr      = {self.ui.m_nodeStar_1,     self.ui.m_nodeStar_2}
    self.m_nodeHeadAni      = {self.ui.m_nodeHeadAni1,   self.ui.m_nodeHeadAni2}

    -- 头像框
    self.m_frameRootArr     = {self.ui.m_frameRoot_1,     self.ui.m_frameRoot_2}
    self.m_headFrameArr     = {self.ui.m_headFrame_1,     self.ui.m_headFrame_2}

    -- 消耗道具
    self.m_iconNumArr       = {self.ui.m_iconNum_1, self.ui.m_iconNum_2, self.ui.m_iconNum_3, self.ui.m_iconNum_4}
    self.m_materialIconArr  = {self.ui.m_materialIcon_1, self.ui.m_materialIcon_2, self.ui.m_materialIcon_3, self.ui.m_materialIcon_4}
    self.m_materialBGArr    = {self.ui.m_materialBG_1, self.ui.m_materialBG_2, self.ui.m_materialBG_3, self.ui.m_materialBG_4}
    self.m_addBtnArr        = {self.ui.m_addBtn_1, self.ui.m_addBtn_2, self.ui.m_addBtn_3, self.ui.m_addBtn_4}

    self.tbSize = self.ui.m_tableView:getViewSize()
    self.tbPosY = self.ui.m_tableView:getPositionY()
    self.oneDollarTimeLeft = 0

    local sf = utils.getSafeSpriteFrame(string.format("hero_head_skin_awake_%s.png", self.m_heroId), "hero_head_skin_awake_53593.png")
    self.ui.m_sprSkin:setSpriteFrame(sf)
    self.ui.m_sprSkin:setScale(68/self.ui.m_sprSkin:getContentSize().height)
    
    
    -- 觉醒等级
    local awakeLv = self.m_heroInfo.awakeLevel
    self.m_selectLevel = awakeLv < HeroAwakeLevel.LV_2 and (awakeLv + 1) or HeroAwakeLevel.LV_2
    self:updateLockStatus()
    self:onClickAwakeImpl(self.m_selectLevel, true)
    -- self:updateHeroOther()
     local awake_challenge_btn = CCCommonUtilsForLua:getPropByIdGroup("general_base", self.m_heroId, "awake_challenge_btn")
     if awake_challenge_btn ~= "" and tonumber(awake_challenge_btn) == 1 then 
        self.ui.m_trainBtn:setVisible(false)
        self.ui.m_pSpriteTrain:setVisible(false)
        self.ui.m_jumpTrainBtn:setVisible(false)
    
         self.ui.m_contentNode:setContentSize(cc.size(540, 145))
         self.ui.m_contentNode:setPositionX(320)
     else 
        self.ui.m_trainBtn:setVisible(true)
        self.ui.m_pSpriteTrain:setVisible(true)
        self.ui.m_pSpriteTrain:setVisible(true)
        self.ui.m_contentNode:setContentSize(cc.size(400, 145))
        self.ui.m_contentNode:setPositionX(265)
     end 

    self.isBottomLibao = false  --是否的的底部礼包UI 
    return true
end

function HeroAwakeView:updateView()
    -- 当前选择的觉醒配置
    self.m_awakeConfig = HeroManager.getHeroAwakeConfig(self.m_heroId, self.m_selectLevel)

    local state = ""
    if self.m_heroInfo.awakeLevel >= self.m_selectLevel then
        state = HeroAwakeStateDialog[self.m_selectLevel]
    else
        state = HeroAwakeUnFinishStateDialog[self.m_selectLevel]
    end
    
    local heroName = CCCommonUtilsForLua:getPropByIdGroup("general_base", self.m_heroId, "name")
    if self.m_heroInfo.awakeLevel > HeroAwakeLevel.LV_NONE then
        heroName = self.m_awakeConfig.awaken_name
    end
    if state then
        self.ui.m_heroName:setString(getLang(heroName) .. getLang(state))
    else
        self.ui.m_heroName:setString(getLang(heroName))
    end

    self:updateHeroBg()
    self:updateHeroHead()
    self:updateBottom()
    self:updateHeroOther()

    -- 觉醒效果
    if self.m_awakeConfig and self.m_awakeConfig.benefits then
        local data = {}
        local hasBenefit = self.m_heroInfo.awakeLevel >= self.m_selectLevel
        for index, value in ipairs(self.m_awakeConfig.benefits) do
            table.insert(data, {
                hasBenefit = hasBenefit,
                value = value,
            })
        end
        self.ui:setTableViewDataSource("m_tableView", data)
    else
        self.ui:setTableViewDataSource("m_tableView", {})
    end
end

function HeroAwakeView:updateHeroBg()
    local isMaxAwakeLevel = self.m_heroInfo.awakeLevel >= self.m_selectLevel
    -- 设置背景
    for index = 1, 2 do
        local heroType = HeroManager.getHeroType(self.m_heroId)
        local frame = CCLoadSprite:call("getSF", HERO_BG[atoi(heroType) + 1])
        if frame then
            self.m_cellBgArr[index]:setSpriteFrame(frame)
        end
    end

    -- 头像框
    local headFrame2 = HeroManager.getHeroAwakeHeadFrame(self.m_selectLevel, 1)
    if headFrame2 then
        self.m_frameRootArr[2]:setVisible(true)
        self.m_headFrameArr[2]:setSpriteFrame(CCLoadSprite:call("loadResource", headFrame2))
    else
        self.m_frameRootArr[2]:setVisible(false)
    end

    if isMaxAwakeLevel then
        self.m_frameRootArr[1]:setVisible(false)
        self.m_frameRootArr[2]:setPositionX(0)
    else
        self.m_frameRootArr[1]:setVisible(true)
        self.m_frameRootArr[2]:setPositionX(102.5)

        local preIndex = self.m_selectLevel-1
        local headFrame1 = HeroManager.getHeroAwakeHeadFrame(preIndex, 1)
        if headFrame1 then
            self.m_frameRootArr[1]:setVisible(true)
            self.m_headFrameArr[1]:setSpriteFrame(CCLoadSprite:call("loadResource", headFrame1))
        else
            self.m_frameRootArr[1]:setVisible(false)
        end
    end
end

function HeroAwakeView:updateHeroHead()
    local isMaxAwakeLevel = self.m_heroInfo.awakeLevel >= self.m_selectLevel

    -- 设置头像
    self.m_picNodeArr[2]:removeAllChildren()
    self.m_nodeHeadAni[2]:removeAllChildren()
    local spr = HeroManager.createHeroHeadAwake(self.m_heroId, self.m_selectLevel)
    if spr then
        spr:setScale(1.2)
        self.m_picNodeArr[2]:addChild(spr)
        if not self.m_heroInfo.obtain or self.m_heroInfo.state == HeroState.Dead then
            CCCommonUtilsForLua:call("setSpriteGray", spr, true)
        end

        for i = 0, 2 do
            local resName = string.format("QueueGlow_%d", i)
            local particle = ParticleController:call("createParticle", resName)
            if particle then
                particle:setPosition(ccp(0, 0)) 
                particle:setScale(1.2)
                self.m_nodeHeadAni[2]:addChild(particle)
            end
        end
    end

    if isMaxAwakeLevel then
        self.ui.m_nodeCell_2:setPositionX(-75)
        self.ui.m_nodeCell_1:setVisible(false)
        self.ui.m_cellBg_2:setPositionX(0)
        self.ui.m_cellBg_1:setVisible(false)
        self.ui.m_arrowSprite:setVisible(false)
    else
        self.ui.m_nodeCell_1:setVisible(true)
        self.ui.m_nodeCell_2:setPositionX(28.5)
        self.ui.m_cellBg_1:setVisible(true)
        self.ui.m_cellBg_2:setPositionX(102.5)
        self.ui.m_arrowSprite:setVisible(true)

        self.m_picNodeArr[1]:removeAllChildren()
        local spr = HeroManager.createHeroHeadAwake(self.m_heroId, self.m_selectLevel-1)
        if spr then
            spr:setScale(1.2)
            self.m_picNodeArr[1]:addChild(spr)
            if not self.m_heroInfo.obtain or self.m_heroInfo.state == HeroState.Dead then
                CCCommonUtilsForLua:call("setSpriteGray", spr, true)
            end
        end
    end
end

function HeroAwakeView:updateLockStatus()
    self.lockStatus = {}
    self.heroMaxLvTbl = {self.m_heroInfo.max_level}
    local showLevel = 0
    for k=HeroAwakeLevel.LV_0, HeroAwakeLevel.LV_2 do
        local awakeConfig = HeroManager.getHeroAwakeConfig(self.m_heroId, k)
        if awakeConfig then
            self.lockStatus[k] = atoi(awakeConfig.show)
            self.ui["m_awakeBtn_" .. k]:setVisible(atoi(awakeConfig.show) == 1)
            self.ui["m_awakeLock_" .. k]:setVisible(self.ui["m_awakeBtn_" .. k]:isVisible() and atoi(awakeConfig.show) == 0) 
            table.insert(self.heroMaxLvTbl, atoi(awakeConfig.max_level_awaken))
            showLevel = atoi(awakeConfig.show) == 1 and showLevel + 1 or showLevel
        else
            self.ui["m_awakeBtn_" .. k]:setVisible(false)
            self.ui["m_awakeLock_" .. k]:setVisible(false)
        end
    end

    if showLevel > 0 and showLevel <=3 then
        local config = showLevelConfig[showLevel]
        for k=1, showLevel do
            self.ui["m_awakeBtn_" .. (k-1)]:setPosition(config.posArr[k])
            self.ui["m_awakeBtn_" .. (k-1)]:setPreferredSize(config.size)
            self.ui["m_sprDiv_" .. (k-1)]:setPosition(ccp(config.size.width, config.size.height*0.5))
            self.ui["m_awakeLock_" .. (k-1)]:setPosition(ccp(config.size.width*0.95, config.size.height*0.8))
        end
    end
end

function HeroAwakeView:updateHeroOther()
    for index = 1, 2 do
        -- 等级
        self.m_lvLabelArr[index]:setString(getLang("683481", self.heroMaxLvTbl[self.m_selectLevel+index]))

        -- 设置星级
        -- self.m_nodeStarArr[index]:getParent():setVisible(true)
        -- self.m_nodeStarArr[index]:removeAllChildren()
        -- self.m_nodeStarBuffArr[index]:removeAllChildren()
        -- local totalcnt = self.m_heroInfo:getMaxStar()
        -- local curStar = self.m_heroInfo:getStar()
        -- if self.m_heroInfo.state ~= HeroState.Captured then
        --     for j = 1, totalcnt do
        --         local iconStar = "icon_xingxing02.png"
        --         if j <= curStar then
        --             iconStar = "icon_xingxing01.png"
        --         end

        --         local frame = CCLoadSprite:call("getSF", iconStar)
        --         if frame then
        --             local spr = CCLoadSprite:createSprite(iconStar)
        --             if spr then
        --                 spr:setPosition(cc.p(0, -(j-1) * 20))
        --                 spr:setScale(0.4)
        --                 self.m_nodeStarBuffArr[index]:addChild(spr)
        --             end
        --         end
        --     end
        -- end
    end
end

function HeroAwakeView:updateCostItem()
    -- 觉醒按钮
    local isMaxAwakeLevel = self.m_selectLevel > HeroAwakeLevel.LV_2

    -- 消耗道具
    local itemCount = 0
    local materialEnough = true
    if self.m_awakeConfig and self.m_awakeConfig.costItems then
        itemCount = #self.m_awakeConfig.costItems
        --[[
            costItem = {
                itemId = atoi(temp[1]),
                count  = atoi(temp[2]),
            }
        ]]
        for index, costItem in ipairs(self.m_awakeConfig.costItems) do
            local numLabel = self.m_iconNumArr[index]
            if numLabel then
                local tinfo = ToolController:call("getToolInfoForLua", costItem.itemId)
                if tinfo then
                    self.m_materialIconArr[index]:removeAllChildren()
                    CCCommonUtilsForLua:createGoodsIcon(costItem.itemId, self.m_materialIconArr[index], CCSize(80, 80))

                    local curCount = tinfo:call("getCNT")
                    if costItem.count > curCount then
                        numLabel:setColor(cc.c3b(255, 0, 0))
                        self.m_addBtnArr[index]:setVisible(true)
                        materialEnough = false

                        local icon = self.m_materialIconArr[index]:getChildByTag(GOODS_ICON_TAG)
                        if icon then
                            CCCommonUtilsForLua:setSpriteGray(icon, true)
                        end
                    else
                        numLabel:setColor(cc.c3b(0, 255, 0))
                        self.m_addBtnArr[index]:setVisible(false)
                    end
                    numLabel:setString(CC_ITOA_2K(curCount).."/"..CC_CMDITOA(costItem.count))
                end
            end
        end
    end

    for index, label in ipairs(self.m_iconNumArr) do
        if index > itemCount then
            label:setVisible(false)
            self.m_materialIconArr[index]:setVisible(false)
            self.m_materialBGArr[index]:setVisible(false)
            self.m_addBtnArr[index]:setVisible(false)
        else
            label:setVisible(true)
            self.m_materialIconArr[index]:setVisible(true)
            self.m_materialBGArr[index]:setVisible(true)
            self.m_materialIconArr[index]:setScale(0.8)

            local posArr = MaterialPositonX[itemCount]
            if posArr and posArr[index] then
                label:setPositionX(posArr[index])
                self.m_materialIconArr[index]:setPositionX(posArr[index])
                self.m_materialBGArr[index]:setPositionX(posArr[index])
                self.m_addBtnArr[index]:setPositionX(posArr[index])
            end
        end
    end

    if self.m_heroInfo.obtain then
        if self.m_awakeConfig.condition_level > self.m_heroInfo.level then
            self.ui.m_levelLimit:setColor(cc.c3b(255, 0, 0))
        else
            self.ui.m_levelLimit:setColor(cc.c3b(0, 255, 0))
        end
        self.ui.m_levelLimit:setString(getLang("683486", self.m_awakeConfig.condition_level)) -- 683486=英雄达{0}级解锁
    
        self.ui.m_awakeBtn:setVisible(not isMaxAwakeLevel)
        self.ui.m_awakeBtn:setEnabled(materialEnough and self.m_heroInfo.awakeLevel == self.m_selectLevel-1)
    else
        self.ui.m_awakeBtn:setEnabled(false)
        self.ui.m_levelLimit:setColor(cc.c3b(255, 0, 0))
        self.ui.m_levelLimit:setString(getLang("683486", self.m_awakeConfig.condition_level)) -- 683486=英雄达{0}级解锁
    end
end

function HeroAwakeView:updateAwakeDone()
    local info = getLang(self.m_awakeConfig.awaken_story)  -- 觉醒剧情
    local viewSize = self.ui.m_contentNode:getContentSize()

    if not self.m_scrollView then
        local scrollView = cc.ScrollView:create()    
        viewSize = CCSize(viewSize.width, viewSize.height)
        scrollView:setViewSize(viewSize)
        scrollView:setPosition(CCPoint(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        self.ui.m_contentNode:addChild(scrollView)
        self.m_scrollView = scrollView
        self.m_ruleContent = cc.Label:createWithSystemFont(info, "Helvetica", 20, cc.size(viewSize.width,0))
        self.m_ruleContent:setColor(cc.c3b(0, 0, 0))
        self.m_scrollView:addChild(self.m_ruleContent)
    end

    self.m_ruleContent:setString(info)
    self.m_scrollView:setContentSize(self.m_ruleContent:getContentSize())
    self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - self.m_ruleContent:getContentSize().height))
end

function HeroAwakeView:updateBottom()
    local isMaxAwakeLevel = self.m_heroInfo.awakeLevel >= self.m_selectLevel
    if isMaxAwakeLevel then
        self.ui.m_awakeDoneRoot:setVisible(true)
        self.ui.m_materialRoot:setVisible(false)
        self:updateAwakeDone()
    else
        self.ui.m_awakeDoneRoot:setVisible(false)
        self.ui.m_materialRoot:setVisible(true)
        self:updateCostItem()
    end
end

function HeroAwakeView:refreshView()
    -- 刷新界面
    local levelIndex = math.max(self.m_heroInfo.awakeLevel, HeroAwakeLevel.LV_0)
    self:onClickAwakeImpl(levelIndex, true)
end

function HeroAwakeView:setExchangeInfo()
    if CCCommonUtilsForLua:isFunOpenByKey("hero_awake_exchange") 
    and self.m_heroInfo.obtain then
        if self.m_heroInfo.awakeLevel == HeroAwakeLevel.LV_NONE 
        and self.m_selectLevel == HeroAwakeLevel.LV_0 
        and not string.isNilOrEmpty(self.m_awakeConfig.exchange_id) then
            self.ui.m_nodeOneDollar:setVisible(true)
            local goldList = LiBaoController.getInstance():getGoldExchangeList()
            local itemData = goldList[self.m_awakeConfig.exchange_id]
            if itemData then
                local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOneDollar, newPrice)
            else
                self.ui.m_btnOneDollar:setVisible(false)
            end
            self.ui.m_splitText:setString(getLang(self.m_awakeConfig.awake_ad_desc))
            local picStr = string.format("%s.png", self.m_awakeConfig.awake_ad_pic or "hero_awake_gift_bag_bg_1")
            self.ui.m_sprOneDollarPoster:setSpriteFrame(utils.getSafeSpriteFrame(picStr))
            self.ui.m_awakeBtn:setPositionY(bottomPosArr[1] + addBottomPos)
            self.ui.m_materialNode:setPositionY(bottomPosArr[2] + addBottomPos)
            self.ui.m_tableView:setPositionY(self.tbPosY + addBottomPos)
            self.ui.m_tableView:setViewSize(cc.size(self.tbSize.width, self.tbSize.height - addBottomPos))
            self.ui.m_tableView:reloadData()
            if self.oneDollarTimeLeft == 0 then
                self:getOneDollarAwakeCdTime()
            end
            if self.oneDollarTimeLeft > 0 then
                self:updateTime()
            end
            self.ui.m_nodeOneAni:removeAllChildren()
            for i = 0, 2 do
                local particle = ParticleController:call("createParticle", "PackageSuperValue_"..i, {0, 0})
                self.ui.m_nodeOneAni:addChild(particle)
                particle:setContentSize(cc.size(9999, 9999))
            end

        else
            self.ui.m_nodeOneDollar:setVisible(false)
            self.ui.m_awakeBtn:setPositionY(bottomPosArr[1])
            self.ui.m_materialNode:setPositionY(bottomPosArr[2])
            self.ui.m_tableView:setPositionY(self.tbPosY)
            self.ui.m_tableView:setViewSize(self.tbSize)
            self.ui.m_tableView:reloadData()
        end
    end
end

function HeroAwakeView:afterPay()
    local function callback()
		postNotification("MsgColseYesNoDialog")
        self.ui.m_nodeBlock:setVisible(true)
    end

    if  self.isBottomLibao  then 
         self.isBottomLibao = false 
         performWithDelay(self, callback, 0.1)
    end 
   
end

function HeroAwakeView:getOneDollarAwakeCdTime()
    local keyStr = string.format("OneDollarAwakeTime_%s_%s", tostring(self.m_heroId), utils.getSelfUid())
    local lastTime= cc.UserDefault:getInstance():getIntegerForKey(keyStr, 0)
    local nowTime = getWorldTime()
    self.oneDollarTimeLeft = 0
    if nowTime - lastTime >= atoi(self.m_awakeConfig.awake_ad_countdown) * 60 then
        cc.UserDefault:getInstance():setIntegerForKey(keyStr, nowTime)
        cc.UserDefault:getInstance():flush()
        self.oneDollarTimeLeft = atoi(self.m_awakeConfig.awake_ad_countdown) * 60
    else
        self.oneDollarTimeLeft = math.max(0, atoi(self.m_awakeConfig.awake_ad_countdown) * 60 + lastTime - nowTime)
    end
end

function HeroAwakeView:updateTime()
    if self.oneDollarTimeLeft > 0 then
        self.ui.m_lblOneDollarCd:setString(CC_SECTOA(self.oneDollarTimeLeft))
        self.oneDollarTimeLeft = self.oneDollarTimeLeft - 1
    end
end

function HeroAwakeView:onEnter()
    self:setTitleName(getLang("683451")) -- 683451=觉醒
    registerScriptObserver(self, self.refreshView, "HeroAwakeView:refreshView")
    registerScriptObserver(self, self.updateCostItem, MSG_REFREASH_TOOL_DATA)
    registerScriptObserver(self, self.afterPay, PAYMENT_COMMAND_RETURN)
    self.entry = self:getScheduler():scheduleScriptFunc(function (  )
        self:updateTime()
    end, 1, false)
end

function HeroAwakeView:onExit()
    unregisterScriptObserver(self, "HeroAwakeView:refreshView")
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
end

function HeroAwakeView:onClickAwake_0()
    self:onClickAwakeImpl(0)
end

function HeroAwakeView:onClickAwake_1()
    self:onClickAwakeImpl(1)
end

function HeroAwakeView:onClickAwake_2()
    self:onClickAwakeImpl(2)
end

function HeroAwakeView:onClickAwakeImpl(selLevel, isUpdate)
    if self.lockStatus[selLevel] ~= 1 then
        if isUpdate then
            selLevel = selLevel - 1
        else
            LuaController:flyHint("","",getLang("102192"))
            return
        end
    end
    self.m_selectLevel = selLevel
    self.ui.m_awakeBtn_0:setEnabled(selLevel ~= HeroAwakeLevel.LV_0)
    self.ui.m_awakeBtn_1:setEnabled(selLevel ~= HeroAwakeLevel.LV_1)
    self.ui.m_awakeBtn_2:setEnabled(selLevel ~= HeroAwakeLevel.LV_2)

    self:updateView()

    self:setExchangeInfo()
end

function HeroAwakeView:onClickAddMat1()
    self:onClickAddMatImpl(1)
end

function HeroAwakeView:onClickAddMat2()
    self:onClickAddMatImpl(2)
end

function HeroAwakeView:onClickAddMat3()
    self:onClickAddMatImpl(3)
end

function HeroAwakeView:onClickAddMat4()
    self:onClickAddMatImpl(4)
end

function HeroAwakeView:onClickAddMatImpl(index)
    local costItem = self.m_awakeConfig.costItems and self.m_awakeConfig.costItems[index]
    local awake_item = self.m_awakeConfig.awake_item
    if costItem then
        local param = {
            hide = atoi(costItem.itemId) == awake_item 
                   and self.m_heroInfo.awakeLevel == HeroAwakeLevel.LV_NONE
        }
        local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        local view = ItemGetMethodView:create(costItem.itemId, param)
        PopupViewController:call("addPopupView", view)
    end
end

function HeroAwakeView:onClickDoAwake()
    Drequire("game.hero.Awaken.AwakeView.HeroAwakeCommand").create(self.m_heroId):send()
end

function HeroAwakeView:onClickBtnSkin()
    -- 跳转时装
    local HeroSkinView2021 = Drequire("game.hero.Awaken.HeroSkinView2021.HeroSkinView2021"):create(self.m_heroId)
    PopupViewController:addPopupInView(HeroSkinView2021)
end

function HeroAwakeView:onClickBtnInfo()
    local params = {}
    params.title = getLang(self.m_awakeConfig.awaken_name)  -- 觉醒后名称
    params.info = getLang(self.m_awakeConfig.awaken_story)  -- 觉醒剧情
    local view = Drequire("game.hero.NewUI_v2.HeroStoryView"):create(params)
    PopupViewController:addPopupView(view)
end

function HeroAwakeView:onClickBtnTrain()
    -- 跳转试炼
    LogController:postEventLog("HeroAwake", {tag = "AwakeToHeroChallenge",uid=PlayerInfoController:getUid(), time=getTimeStamp()})
    require("game.hero.Awaken.Trial.HeroAwakenTrialController").getInstance():openMainView()
end

function HeroAwakeView:onClickJumpTrain()
    -- 跳转试炼
    self:onClickBtnTrain()
end

function HeroAwakeView:onClickReplay()
    -- 回放视频
    local view = Drequire("game.hero.Awaken.AwakeView.HeroAwakeShowView"):create(self.m_heroId, 2)
    PopupViewController:call("addPopupView", view)
end

function HeroAwakeView:onClickOneDollar()
    if self.m_awakeConfig.condition_level > self.m_heroInfo.level then
        LuaController:flyHint("","",getLang("683615"))
    else

        self.isBottomLibao  = true 
        LogController:postEventLog("HeroAwake", {tag = "OneDollarBuy",uid=PlayerInfoController:getUid(), time=getTimeStamp(), heroId=self.m_heroId})
        self.ui.m_btnOneDollar:setEnabled(false)
        LiBaoController.getInstance():callPayment(self.m_awakeConfig.exchange_id)

    end
end

function HeroAwakeView:onClickConfirmOneDollar()
    LogController:postEventLog("HeroAwake", {tag = "OneDollarConfirm",uid=PlayerInfoController:getUid(), time=getTimeStamp(), heroId=self.m_heroId})
    self.ui.m_nodeBlock:setVisible(false)
	HeroManager.updateAwakeLevel(self.m_heroId, HeroAwakeLevel.LV_0)
    self:refreshView()
    local view = Drequire("game.hero.Awaken.AwakeView.HeroAwakeShowView"):create(self.m_heroId, 2)
    PopupViewController:call("addPopupView", view)
end

return HeroAwakeView