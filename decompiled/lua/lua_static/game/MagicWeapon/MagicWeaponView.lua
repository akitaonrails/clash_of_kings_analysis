local MagicWeaponView = class('MagicWeaponView', PopupBaseView)
local MagicWeaponController = require("game.MagicWeapon.MagicWeaponController").getInstance()
local WEAPON_FLOAT_ACTION_TAG = 53110499

function MagicWeaponView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuide_ytlds_duihua_face") -- 引导资源
    local view = MagicWeaponView.new()
    Drequire("game.MagicWeapon.MagicWeaponView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function MagicWeaponView:onEnter()
	registerScriptObserver(self, self.onWeaponUpgrade, "MagicWeaponView_onWeaponUpgrade")
    registerScriptObserver(self, self.onRuneUpgrade, "MagicWeaponView_onRuneUpgrade")
    registerScriptObserver(self, self.onPaySuccess, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.showCloud, "Msg_MagicWeapon_showCloud")
    registerScriptObserver(self, self.closeCloud, "Msg_MagicWeapon_closeCloud")

    if CCCommonUtilsForLua:isFunOpenByKey("magic_weapon_guide") then
        LuaScriptGuideController:getInstance():push("54073588")
    end
end

function MagicWeaponView:onExit()
    unregisterScriptObserver(self, "MagicWeaponView_onWeaponUpgrade")
    unregisterScriptObserver(self, "MagicWeaponView_onRuneUpgrade")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "Msg_MagicWeapon_showCloud")
    unregisterScriptObserver(self, "Msg_MagicWeapon_closeCloud")
    self:stopWeaponFloatAction()
end

function MagicWeaponView:onPaySuccess()
    self:refreshConsumeNode()
    self:refreshArrow()
end

function MagicWeaponView:onWeaponUpgrade()
    self.ui.m_upgradeBtn:setEnabled(true)
    if self.m_partMap[self.m_weaponData.weaponId] then
        self.m_partMap[self.m_weaponData.weaponId]:refresh()
    end
    self:setRuneData() -- 刷一下符文 有可能有解锁的
    self:refreshTabState()
    self:refreshPower(true)
    self:refreshArrow()
    self:showUpgradeSpine()
end

function MagicWeaponView:onRuneUpgrade()
    self.ui.m_upgradeBtn:setEnabled(true)

    local data = self.m_weaponData.runeList[self.m_runeIndex]
    if data then
        self.m_runeData = data
        if self.m_runeArray[self.m_runeIndex] then
            self.m_runeArray[self.m_runeIndex]:refresh(data)
            self.m_runeArray[self.m_runeIndex]:showUpgradeSpine()
        end
    end

    self:refreshTabState()
    self:refreshPower(true)
    self:refreshArrow()
end

function MagicWeaponView:initView()
    self.m_tab = 1
    self.m_runeIndex = 1
    self.m_consumeNodeNum = 0

    -- 适配
    local height = cc.Director:getInstance():getIFWinSize().height
    if height < 1336 then
        local scale = height / 1336
        local disHeight = (1336 - height) / 2
        self.ui.m_topBg:setScale(scale)

        self.ui.m_topNode:setPositionY(self.ui.m_topNode:getPositionY() + disHeight)
        self.ui.m_topBg:setPositionY(self.ui.m_topBg:getPositionY() - disHeight / 2)
    end

    if height > 1139 then
        local disHeight = (height - 1139) / 2
        local size = self.ui.m_showList:getContentSize()
        self.ui.m_showList:setContentSize(cc.size(size.width, size.height + disHeight))
    end

    self:setTitleName(getLang("53110402"))
    self:initBaseUI()
    self:refreshTabState()
    self:refreshPower()

    return true
end

function MagicWeaponView:showCloud()
    ccb["cloud"] = ccb["cloud"] or {}

    local winsize = cc.Director:getInstance():getIFWinSize()
    local aniNode = CCBReaderLoad("CloudLua", cc.CCBProxy:create(), self)
    aniNode:setPosition(winsize.width * 0.5, winsize.height * 0.5)
    self.ui.m_cloudNode:addChild(aniNode)
    local animationManager = ccb["cloud"]["mAnimationManager"]
    animationManager:runAnimationsForSequenceNamed("FadeIn")
end

function MagicWeaponView:closeCloud()
    self.ui.m_cloudNode:removeAllChildren()
end

function MagicWeaponView:showUpgradeSpine()
    if not self.m_anim then
        self.m_anim = utils.createSpineAnimation("sk_MagicWeapon_Effect_face.atlas", "skinparticle/MagicWeapon_Effect.json")
        if self.m_anim then
            self.ui.m_spineNode:addChild(self.m_anim)
        end
    end
    if self.m_anim then
        self.m_anim:setPositionY(-10)
        self.m_anim:setAnimation(0, "animation1", false)
    end
end 

function MagicWeaponView:initBaseUI()
    self.m_partMap = {}
    local partOne = nil
    for i = 1, 6 do
        local node = Drequire("game.MagicWeapon.MagicWeaponPart"):create(i)
        node:setParent(self)
        self.ui["m_nodePart"..i]:addChild(node)
        self.m_partMap[node:getWeaponId()] = node
        if i == 1 then
            partOne = node
        end
    end

    self.m_runeArray = {}
    for i = 1, 3 do
        local node = Drequire("game.MagicWeapon.MagicWeaponRune"):create()
        self.ui["m_nodeRune"..i]:addChild(node)
        node:setParent(self)
        table.insert(self.m_runeArray, node)
    end

    partOne:setChoose() -- 进来默认选中第一个

    self:refreshArrow()
end

function MagicWeaponView:setRuneData()
    local runeList = self.m_weaponData.runeList
    if #runeList == 3 then
        for i = 1, 3 do
            self.m_runeArray[i]:setData(self.m_weaponData, runeList[i], i)
        end
    end
    self.m_runeData = self.m_weaponData.runeList[self.m_runeIndex] -- 需要刷一下 可能有解锁的
end

function MagicWeaponView:refreshWeaponData()
    local levelData = MagicWeaponController:getWeaponLevelData(self.m_weaponData.weaponId, self.m_weaponData.level)
    local icon = levelData.icon
    if levelData.icon_full then
        icon = levelData.icon_full
    end
    local spWeapon = CCLoadSprite:call("getSF", icon..".png")
    if spWeapon then
        self.ui.m_weaponSp:setSpriteFrame(spWeapon)
        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 120, true)
        self:startWeaponFloatAction()
    end

    local name = self.m_weaponData.xmlData.name
    local stageName = self.m_weaponData.xmlData.stageName
    self.ui.m_name:setString(getLang(name))

    self.ui.m_nameDes:setPositionX(self.ui.m_name:getContentSize().width + self.ui.m_name:getPositionX() + 5)
    local des = getLang(levelData.stage_name)..getLang("53110405", levelData.stage_level, levelData.stage_level_max)
    self.ui.m_nameDes:setString(des)
    self.ui.m_nameDes:setColor(MagicWeaponController:getWeaponLabelColor(levelData.color))

    if levelData.stage_level == levelData.stage_level_max then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, getLang("53110409"))
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, getLang("53110407"))
    end

    self:updateBottomLabel("", false)

    if MagicWeaponController:checkWeaponNotMax(self.m_weaponData) then
        self.ui.m_upgradeBtn:setVisible(true)
        self.ui.m_consumeNode:setVisible(true)
        self:refreshConsumeNode()
    else
        -- 满级
        self.ui.m_upgradeBtn:setVisible(false)
        self.ui.m_consumeNode:setVisible(false)
        self:updateBottomLabel(getLang("53110408"), false)
    end
end

function MagicWeaponView:startWeaponFloatAction()
    if not self.ui or not self.ui.m_weaponSp then
        return
    end

    local weaponSp = self.ui.m_weaponSp
    if not self.m_weaponSpOriginY then
        self.m_weaponSpOriginY = weaponSp:getPositionY()
    end

    weaponSp:stopActionByTag(WEAPON_FLOAT_ACTION_TAG)
    weaponSp:setPositionY(self.m_weaponSpOriginY)

    local moveUp = cc.MoveBy:create(1, cc.p(0, 12))
    local moveDown = cc.MoveBy:create(1, cc.p(0, -12))
    local seq = cc.Sequence:create(moveUp, moveDown)
    local action = cc.RepeatForever:create(seq)
    action:setTag(WEAPON_FLOAT_ACTION_TAG)
    weaponSp:runAction(action)
end

function MagicWeaponView:stopWeaponFloatAction()
    if not self.ui or not self.ui.m_weaponSp then
        return
    end

    local weaponSp = self.ui.m_weaponSp
    weaponSp:stopActionByTag(WEAPON_FLOAT_ACTION_TAG)
    if self.m_weaponSpOriginY then
        weaponSp:setPositionY(self.m_weaponSpOriginY)
    end
end

function MagicWeaponView:refreshRuneData()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, getLang("102270"))
    local name = luaXmlController:getPropByIdGroup("luaxml_magic_weapon_rune", self.m_runeData.runeId, "name")
    local maxLevel = luaXmlController:getPropByIdGroup("luaxml_magic_weapon_rune", self.m_runeData.runeId, "max_level")
    self.ui.m_name:setString(getLang(name))

    self.ui.m_nameDes:setString("")

    self:updateBottomLabel("", false)

    if MagicWeaponController:checkRuneNotMax(self.m_weaponData, self.m_runeData, self.m_runeIndex) then
        self.ui.m_upgradeBtn:setVisible(true)
        self.ui.m_consumeNode:setVisible(true)
        self:refreshConsumeNode()
    else
        self.ui.m_upgradeBtn:setVisible(false)
        self.ui.m_consumeNode:setVisible(false)
        if self.m_runeData.lock == "0" then -- 没解锁
            local unlockData = MagicWeaponController:getRuneUnlockWeaponData(self.m_weaponData.weaponId, self.m_runeIndex)
            local colorStr = MagicWeaponController:getWeaponLabelColorStr(unlockData.color)
            local name = unlockData.stage_name
            local str = "<s 20>".."<c bcbcbcff>"..getLang("53110411", colorStr..getLang(name).."<c bcbcbcff>") -- 神器{0}时解锁
            self:updateBottomLabel(str, true)
        elseif tonumber(self.m_runeData.runeLevel) < tonumber(maxLevel) then
            -- 不能升了 需要升神器
            local nextData = MagicWeaponController:getRuneCanUpgradeWeaponLevelData(self.m_weaponData, self.m_runeData, self.m_runeIndex)
            local name = ""
            local colorStr = ""
            if nextData then
                colorStr = MagicWeaponController:getWeaponLabelColorStr(nextData.color)
                name = nextData.stage_name
            end
            local str = "<s 20>".."<c bcbcbcff>"..getLang("53110412", colorStr..getLang(name).."<c bcbcbcff>") -- 53110412=已达当前上限，神器{0}时解锁更高等级
            self:updateBottomLabel(str, true) 
        else
            -- 满级 
            self:updateBottomLabel(getLang("53110413"), false) -- 该符文已满级
        end
    end
end

function MagicWeaponView:updateBottomLabel(str, needColor)
    if self.m_richLabel then
        self.m_richLabel:removeFromParent()
        self.m_richLabel = nil
    end 
    local label = self.ui.m_bottomLabel
    if needColor then
        self.m_richLabel = IFHyperlinkText:call("create", str, cc.size(500, 0), true)
        label:getParent():addChild(self.m_richLabel)
        self.m_richLabel:setPosition(label:getPosition())
        self.m_richLabel:setAnchorPoint(label:getAnchorPoint())
        label:setString("")
    else
        label:setString(str)
    end
end

function MagicWeaponView:refreshTabState()
    if self.m_tab == 1 then
        self.ui.m_btnLeft:setEnabled(false)
        self.ui.m_btnRight:setEnabled(true)
        self.ui.m_weaponSp:setVisible(true)
        self.ui.m_runeNode:setVisible(false)
        self:refreshWeaponData()
    else 
        self.ui.m_btnLeft:setEnabled(true)
        self.ui.m_btnRight:setEnabled(false)
        self:stopWeaponFloatAction()
        self.ui.m_weaponSp:setVisible(false)
        self.ui.m_runeNode:setVisible(true)
        self:refreshRuneData()
    end
    self:refreshAttShowList()
end

function MagicWeaponView:refreshAttShowList()
    if not self.m_scrollView then
        self:initScrollView()
    end
    self.m_scrollView:getContainer():removeAllChildren()

    local dataList = nil
    local nextDataList = nil

    if self.m_tab == 1 then
        dataList = MagicWeaponController:getWeaponLevelAttList(self.m_weaponData)
        nextDataList = MagicWeaponController:getWeaponLevelAttData(self.m_weaponData.weaponId, tostring(tonumber(self.m_weaponData.level) + 1))
    else
        dataList = MagicWeaponController:getRuneLevelAttList(self.m_runeData)
        nextDataList = MagicWeaponController:getRuneLevelAttData(self.m_runeData.runeId, tostring(tonumber(self.m_runeData.runeLevel) + 1))
    end

    if dataList == nil then
        return
    end

    local nextDataMap = {}
    if nextDataList then
        for _, nd in ipairs(nextDataList) do
            nextDataMap[nd.attDes] = nd
        end
    end

    if nextDataList then
        local dataSet = {}
        for _, d in ipairs(dataList) do
            dataSet[d.attDes] = true
        end
        for _, nd in ipairs(nextDataList) do
            if not dataSet[nd.attDes] then
                table.insert(dataList, {attDes = nd.attDes, value = 0, type = nd.type, sign = nd.sign})
            end
        end
    end

    local height = #dataList * 40
    local viewSize = self.ui.m_showList:getContentSize()
    if height < viewSize.height then
        height = viewSize.height
    end

    self.m_scrollView:setContentSize(cc.size(viewSize.width, height))

    for i = 1, #dataList do
        local node = Drequire("game.MagicWeapon.MagicWeaponLabelNode"):create()
        node:setData(2, dataList[i], nextDataMap[dataList[i].attDes])
        node:setPosition(0, height - 40 * (i - 1) - 40)
        self.m_scrollView:addChild(node)
    end
    self.m_scrollView:setBounceable(height > viewSize.height)
    self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - height))
end

function MagicWeaponView:initScrollView()
    self.m_scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_showList:getContentSize()
    self.m_scrollView:setViewSize(viewSize)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setPosition(cc.p(0,0))
    self.m_scrollView:setScale(1.0)
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.ui.m_showList:addChild(self.m_scrollView)
end

function MagicWeaponView:resetRuneChoose()
    self.m_runeIndex = 1
    for i = 1, 3 do
        self.m_runeArray[i]:setChoose(i == self.m_runeIndex)
    end
    self.m_runeData = self.m_weaponData.runeList[self.m_runeIndex]
end 

function MagicWeaponView:chooseWeapon(data, tab)
    self.m_weaponData = data
    self:setRuneData()
    self:resetRuneChoose()
    if tab then
        self.m_tab = tab
    end

    self:refreshTabState()
end

function MagicWeaponView:chooseRune(data, index)
    self.m_runeIndex = index
    self.m_runeData = data
    self.m_tab = 2
    self:refreshTabState()
end

function MagicWeaponView:refreshConsumeNode()
    local consumeArr = {}
    if self.m_tab == 1 then
        local levelData = MagicWeaponController:getWeaponLevelData(self.m_weaponData.weaponId, self.m_weaponData.level)
        local consumeStr = levelData.item
        consumeArr = string.split(consumeStr, "|")
    else
        local xmlData = luaXmlController:getPropDictByIdGroup("luaxml_magic_weapon_rune", self.m_runeData.runeId)
        local levelData = MagicWeaponController:getRuneLevelData(xmlData.upgrade_type, self.m_runeData.runeLevel)
        local consumeStr = levelData.item
        consumeArr = string.split(consumeStr, "|")
    end

    self.ui.m_upgradeBtn:setEnabled(true)

    if #consumeArr ~= self.m_consumeNodeNum then
        self.ui.m_consumeNode:removeAllChildren()
        self.m_consumeNodeArr = {} 
        self.m_consumeNodeNum = #consumeArr

        for i, consume in ipairs(consumeArr) do
            local vec = string.split(consume, ";")
            if #vec == 2 then
                local itemId = vec[1]
                local count = vec[2]
                local node = Drequire("game.MagicWeapon.MagicWeaponConsumeNode"):create(itemId, count)
                node:setData(itemId, count)
                self.ui.m_consumeNode:addChild(node)
                if self.m_consumeNodeNum == 2 then
                    node:setPositionX(i % 2 == 1 and -150 or 150) -- 从左往右
                elseif self.m_consumeNodeNum == 3 then
                    node:setPositionX(-200 + (i - 1) * 200)
                end
                self.m_consumeNodeArr[i] = node
                if not node:isEnough() then
                    self.ui.m_upgradeBtn:setEnabled(false)
                end
            end
        end
    else 
        for i, consume in ipairs(consumeArr) do
            local vec = string.split(consume, ";")
            if #vec == 2 then
                local itemId = vec[1]
                local count = vec[2]
                self.m_consumeNodeArr[i]:setData(itemId, count)
                if not self.m_consumeNodeArr[i]:isEnough() then
                    self.ui.m_upgradeBtn:setEnabled(false)
                end
            end
        end
    end
end

function MagicWeaponView:refreshPower(needAni)
    if MagicWeaponController:checkPowerOpen() then
        self.ui.m_powerNode:setVisible(true)
        local power = MagicWeaponController:getSystemPower()
        if not self.m_power then
            self.m_power = power
        else
            if needAni and PowerCtrl:isOpenUpgradeFlyPower() then
                local addPower = power - self.m_power
                PowerCtrl:getInstance():showPowerAni(self, addPower)
            end
        end
        self.ui.m_powerNum:setString(CC_CMDITOA(power))
    else
        self.ui.m_powerNode:setVisible(false)
    end
end

function MagicWeaponView:refreshArrow()
    for i, rune in ipairs(self.m_runeArray) do
        rune:refreshArrow()
    end
    for _, weapon in pairs(self.m_partMap) do
        weapon:refreshArrow()
    end
end

function MagicWeaponView:onClickBtn1()
    self.m_tab = 1
    self:refreshTabState()
end

function MagicWeaponView:onClickBtn2()
    self.m_tab = 2
    self:refreshTabState()
end

function MagicWeaponView:onClickAtt()
    local view = Drequire('game.MagicWeapon.MagicWeaponAttView'):create()
    PopupViewController:addPopupView(view)
end

function MagicWeaponView:onClickBook()
    local view = Drequire('game.MagicWeapon.MagicWeaponBookView'):create()
    PopupViewController:addPopupView(view)
end

function MagicWeaponView:onClickUpgrade()
    self.ui.m_upgradeBtn:setEnabled(false)
    if self.m_tab == 1 then
        require("game.MagicWeapon.MagicWeaponCommands"):reqWeaponUpgrade(self.m_weaponData.weaponId)
    elseif self.m_tab == 2 then
        require("game.MagicWeapon.MagicWeaponCommands"):reqRuneUpgrade(self.m_weaponData.weaponId, self.m_runeData.runeId)
    end
end


return MagicWeaponView