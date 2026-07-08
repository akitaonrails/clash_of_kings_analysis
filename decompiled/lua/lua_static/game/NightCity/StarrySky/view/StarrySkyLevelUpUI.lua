local StarrySkyLevelUpUI = class("StarrySkyLevelUpUI", PopupBaseView)

local StarrySkyAttributeCell = class("StarrySkyAttributeCell", cc.Layer)

local attributeIcons = {"icon_liangduyanjiu.png", "icon_suduyanjiu.png", "icon_juliyanjiu.png"}
local attributeNames = {"672835", "672836", "672837"} -- 亮度研究、速度研究、距离研究
local attributeFirstEnter = {}

function StarrySkyAttributeCell:create(requireUpdateCB)
    local node = StarrySkyAttributeCell.new()
	Drequire("game.NightCity.StarrySky.view.StarrySkyAttributeCell_ui"):create(node, 1)
    node:initNode(requireUpdateCB)
	return node
end

function StarrySkyAttributeCell:initNode(requireUpdateCB)
    self.requireUpdateCB = requireUpdateCB
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pLevelUpBtn, getLang("672838"))    -- 研究
    self.ui.m_pLevelUpProgress = tolua.cast(self.ui.m_pLevelUpProgress, "cc.ProgressTimer")
    self.ui.m_pLevelUpProgress:setPercentage(0)

    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
    local json = _rootPath.."dresource/sk_StarrySkyProgressBloom.json"
    local atlas = _rootPath.."dresource/sk_StarrySkyAll_Spine.atlas"
    local progressBloom = IFSkeletonAnimation:call("create", json, atlas)
    progressBloom:setAnimation(0, "animation", true)
    progressBloom:setVisible(false)
    self.ui.m_pVFXNode:addChild(progressBloom)

    local function onNodeEvent( event )
		if event == "enter" then
			self:registerEvents()
	    elseif event == "exit" then
			self:unregisterEvents()
	    end
	end
    
	self:registerScriptHandler(onNodeEvent)

    self.targetPercent = 0
    local updateNode = cc.Node:create()
    self:addChild(updateNode)
    scheduleUpdate(updateNode, function(what, dt)
        local percent = self.ui.m_pLevelUpProgress:getPercentage()
        if percent < self.targetPercent then
            progressBloom:setVisible(true)
            progressBloom:setPositionX(percent * 260 / 100)
            local newPercent = percent + dt * 200
            newPercent = clampForScalar(0, 100, newPercent)
            self.ui.m_pLevelUpProgress:setPercentage(newPercent)
            self.ui.m_pProgressLabel:setString(string.format("%.1f%%", math.floor(newPercent * 10 + 0.5) / 10))
        else
            progressBloom:setVisible(false)
            self.ui.m_pProgressLabel:setString(string.format("%.1f%%", self.targetPercent))
        end
    end)
end

function StarrySkyAttributeCell:registerEvents()
    gNotifierCenter:listen("starry_sky_star_base_updated", self.refreshProData, self)

    registerScriptObserver(self, self.refreshItemInfo, PAYMENT_COMMAND_RETURN)
end

function StarrySkyAttributeCell:unregisterEvents()
    gNotifierCenter:ignore("starry_sky_star_base_updated", self.refreshProData, self)

    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function StarrySkyAttributeCell:refreshProData(starData)
    local starPros = starData.data
    self:refreshCell(self.index, starPros.level, starPros.proArr, self.upgradeGroup, starData.from)
end

function StarrySkyAttributeCell:refreshCell(index, level, starPros, upgradeGroup, from)
    self.index = index
    self.starPro = starPros[index]
    self.upgradeGroup = upgradeGroup
    self.ui.m_pAttributeIcon:setSpriteFrame(attributeIcons[index])
    self.ui.m_pAttributeNameLabel:setString(getLang(attributeNames[index]))

    local starBaseModel = StarrySkyController.getInstance():getStarBaseModel()
    local starConfig = starBaseModel:getStarBaseConfig(self.starPro.baseId)

    if level < starConfig.maxlevel then
        local starLevelUpModel = StarrySkyController.getInstance():getStarLevelUpModel()
        local config = starLevelUpModel:getStarLevelConfig(level + 1, upgradeGroup)
        local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(config.effect))
        local value = DataController.LuaEffectController:getEffectFormatStr(config.effect, config.effect_value)

        local progress = self.starPro.exp / config.charge
        progress = clampForScalar(0, 1, progress)
        if tostring(from) == "star_level_up_one_key" then
            progress = 1
        end
        self.targetPercent = progress * 100
        if not attributeFirstEnter[index] then
            attributeFirstEnter[index] = true
            self.ui.m_pLevelUpProgress:setPercentage(progress * 100)
            self.ui.m_pProgressLabel:setString(string.format("%.1f%%", math.floor(progress * 1000 + 0.5) / 10))
        end

        self.ui.m_pDetail:setString(desc)
        self.ui.m_pLevelUp:setString(value)

        local starLevelUpModel = StarrySkyController.getInstance():getStarLevelUpModel()
        self.itemConfig = config
        self:refreshItemInfo()

        local starBaseModel = StarrySkyController.getInstance():getStarBaseModel()
        local baseConfig = starBaseModel:getStarBaseConfig(self.starPro.baseId)
        local updateEnabled = (self.starPro.exp < config.charge) and (level < baseConfig.maxlevel)
        if tostring(from) == "star_level_up_one_key" then
            updateEnabled = false
        end
        if updateEnabled then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_pLevelUpBtn, getLang("672838"))
            self.ui.m_pLevelUpBtn:setColor(cc.c3b(255,255,255))
        else
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_pLevelUpBtn, "")
            self.ui.m_pLevelUpBtn:setColor(cc.c3b(100,100,100))
        end
        self.ui.m_pUpdateFinishedSprite:setVisible(not updateEnabled)
        self.ui.m_pLevelUpBtn:setEnabled(updateEnabled)
    else
        self.targetPercent = 100
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_pLevelUpBtn, "")
        self.ui.m_pLevelUpBtn:setColor(cc.c3b(100,100,100))
        self.ui.m_pUpdateFinishedSprite:setVisible(true)
        self.ui.m_pLevelUpBtn:setEnabled(false)
    end
end

function StarrySkyAttributeCell:formatNumber(number)
    if number >= 1000000000 then
        number = number / 1000000000
        return string.format("%.1fG", number)
    elseif number >= 1000000 then
        number = number / 1000000
        return string.format("%.1fM", number)
    elseif number >= 1000 then
        number = number / 1000
        return string.format("%.1fK", number)
    else
        return tostring(number)
    end
end

function StarrySkyAttributeCell:refreshItemInfo()
    local itemInfo = ToolController:call("getToolInfoForLua", self.itemConfig.item)
    local icon = itemInfo:getProperty("icon")..".png"
    local count = itemInfo:call("getCNT")
    self.ui.m_pItemCount:setString(string.format("%d/%s", self.itemConfig.item_count, self:formatNumber(count)))
    self.ui.m_pItemCount:setTextColor(count < self.itemConfig.item_count and cc.c4b(255,0,0,255) or cc.c4b(255,255,255,255))
    self.ui.m_pItemIcon:setSpriteFrame(icon)
end

function StarrySkyAttributeCell:onAddItemClicked()
    local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(tostring(self.itemConfig.item))
    PopupViewController:call("addPopupView", view)
end

function StarrySkyAttributeCell:onLevelUpClicked()
    if self.requireUpdateCB then
        self.requireUpdateCB(self.index, self.starPro.proType)
    end
end

--------------------------------------------------------------------------------------------------------------------------------------

function StarrySkyLevelUpUI:create(starData, closeCB)
    local node = StarrySkyLevelUpUI.new()
    Drequire("game.NightCity.StarrySky.view.StarrySkyLevelUpUI_ui"):create(node, 0)
    node:initNode(starData, closeCB)
    return node
end

function StarrySkyLevelUpUI:initNode(starData, closeCB)
    attributeFirstEnter = {}

    self.closeCB = closeCB
    self.starLevelUpState = false
    self.starData = starData
    local starBaseModel = StarrySkyController.getInstance():getStarBaseModel()
    local starConfig = starBaseModel:getStarBaseConfig(starData.baseId)
    self.ui.m_pStarIcon:setSpriteFrame(starConfig.icon..".png")
    self.ui.m_pStarIcon2:setSpriteFrame(starConfig.icon..".png")
    self.ui.m_pTitleLabel:setString(getLang("221266")) -- 升级
    self.ui.m_pAdvanceLabel:setString(getLang("672840"))
    self.ui.m_pStarName:setString(getLang(starConfig.name))

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pLevelUpBtn, getLang("221266")) -- 升级

    self:initTableView()

    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
    local json = _rootPath.."dresource/sk_StarrySkyBreath.json"
    local atlas = _rootPath.."dresource/sk_StarrySkyBreath_Spine.atlas"
    local breath = IFSkeletonAnimation:call("create", json, atlas)
    breath:setAnimation(0, "animation", true)
    self.ui.m_pAttributeNode:addChild(breath)

    json = _rootPath.."dresource/sk_StarrySkyUpdateTip.json"
    atlas = _rootPath.."dresource/sk_StarrySkyAll_Spine.atlas"
    local updateTip = IFSkeletonAnimation:call("create", json, atlas)
    updateTip:setAnimation(0, "animation", true)
    updateTip:setVisible(false)
    self.updateTip = updateTip
    self.ui.m_pUpdateBtnNode:addChild(updateTip)

    self:refreshStarData({data=starData, from="init"})

    local updateNode = cc.Node:create()
    self:addChild(updateNode)
    scheduleUpdate(updateNode, function(what, dt)
        local formatedTime = nil
        local deltaTime = self.starData.nextRefreshTime / 1000 - getTimeStamp()
        if deltaTime > 0 then
            local day = math.floor(deltaTime / 86400)
            deltaTime = deltaTime % 86400
            local hour = math.floor(deltaTime / 3600)
            deltaTime = deltaTime % 3600
            local minute = math.floor(deltaTime / 60)
            local second = deltaTime % 60
            if day > 0 then
                formatedTime = string.format("%dd %02d:%02d:%02d", day, hour, minute, second)
            else
                formatedTime = string.format("%02d:%02d:%02d", hour, minute, second)
            end
        else
            formatedTime = "00:00:00"
        end
        self.ui.m_pCountDownLabel:setString(getLang("672846")..formatedTime)
    end)

    StarrySkyController.getInstance():reqStarFieldData(self.starData.fieldId)

    self:updateLevelUpBtn()
end

function StarrySkyLevelUpUI:onEnter()
    self:registerEvents()
end

function StarrySkyLevelUpUI:onExit()
    self:unregisterEvents()

    if self.closeCB then
        self.closeCB(self.starData.baseId, self.starLevelUpState)
    end
end

function StarrySkyLevelUpUI:checkResourceEnough()
    local starBaseModel = StarrySkyController.getInstance():getStarBaseModel()
    local starConfig = starBaseModel:getStarBaseConfig(self.starData.baseId)
    local upgradeGroup = {starConfig.upgrade_brightness, starConfig.upgrade_speed, starConfig.upgrade_distance}

    local starLevelUpModel = StarrySkyController.getInstance():getStarLevelUpModel()
    local neededItems = {}
    for k,v in pairs(upgradeGroup) do
        local levelUpConfig = starLevelUpModel:getStarLevelConfig(self.starData.level + 1, v)
        local remainingChargeTime = levelUpConfig.charge - self.starData.proArr[k].exp
        local needCount = remainingChargeTime * levelUpConfig.item_count
        if not neededItems[levelUpConfig.item] then
            neededItems[levelUpConfig.item] = 0
        end
        neededItems[levelUpConfig.item] = neededItems[levelUpConfig.item] + needCount
    end

    for k,v in pairs(neededItems) do
        local itemInfo = ToolController:call("getToolInfoForLua", k)
        local count = itemInfo:call("getCNT")
        if count < v then
            return false
        end
    end
    return true
end

function StarrySkyLevelUpUI:updateLevelUpBtn()
    local resourceEnough = self:checkResourceEnough()
    self.ui.m_pLevelUpBtn:setEnabled(resourceEnough)
    self.updateTip:setVisible(resourceEnough)
end

function StarrySkyLevelUpUI:refreshStarData(data)
    local starData = data.data
    if not self.lastLevel then
        self.lastLevel = starData.level
    end
    local starBaseModel = StarrySkyController.getInstance():getStarBaseModel()
    local starConfig = starBaseModel:getStarBaseConfig(starData.baseId)

    if starData.level < starConfig.maxlevel then
        local starLevelUpModel = StarrySkyController.getInstance():getStarLevelUpModel()
        local upgradeBrightnessCfg = starLevelUpModel:getStarLevelConfig(starData.level + 1, starConfig.upgrade_brightness)
        local upgradeSpeedCfg = starLevelUpModel:getStarLevelConfig(starData.level + 1, starConfig.upgrade_speed)
        local upgradeDistanceCfg = starLevelUpModel:getStarLevelConfig(starData.level + 1, starConfig.upgrade_distance)

        local brightnessDesc = getLang(DataController.LuaEffectController:getEffectDescStrNew(upgradeBrightnessCfg.effect))
        local speedDesc = getLang(DataController.LuaEffectController:getEffectDescStrNew(upgradeSpeedCfg.effect))
        local distanceDesc = getLang(DataController.LuaEffectController:getEffectDescStrNew(upgradeDistanceCfg.effect))

        local brightness = starLevelUpModel:getTotalEffectValue(starData.level + 1, starData.proArr[1].exp, starConfig.upgrade_brightness)
        local brightnessValue = DataController.LuaEffectController:getEffectFormatStr(upgradeBrightnessCfg.effect, brightness)

        local speed = starLevelUpModel:getTotalEffectValue(starData.level + 1, starData.proArr[2].exp, starConfig.upgrade_speed)
        local speedValue = DataController.LuaEffectController:getEffectFormatStr(upgradeSpeedCfg.effect, speed)

        local distance = starLevelUpModel:getTotalEffectValue(starData.level + 1, starData.proArr[3].exp, starConfig.upgrade_distance)
        local distanceValue = DataController.LuaEffectController:getEffectFormatStr(upgradeDistanceCfg.effect, distance)

        self.ui.m_pStarLevel:setString("LV."..starData.level)
        self.ui.m_pDetail1:setString(brightnessDesc)
        self.ui.m_pLevelUp1:setString(brightnessValue)
        self.ui.m_pDetail2:setString(speedDesc)
        self.ui.m_pLevelUp2:setString(speedValue)
        self.ui.m_pDetail3:setString(distanceDesc)
        self.ui.m_pLevelUp3:setString(distanceValue)
    end

    -- if starData.proArr[1].exp >= upgradeBrightnessCfg.charge 
    --     and starData.proArr[2].exp >= upgradeSpeedCfg.charge 
    --     and starData.proArr[3].exp >= upgradeDistanceCfg.charge then
    --         self.ui.m_pLevelUpBtn:setEnabled(true)
    --         self.updateTip:setVisible(true)
    -- else
    --     self.ui.m_pLevelUpBtn:setEnabled(false)
    --     self.updateTip:setVisible(false)
    -- end
    if tostring(data.from) == "star_level_up_one_key" then
        self.ui.m_pLevelUpBtn:setEnabled(false)
        self.updateTip:setVisible(false)
        local delay = cc.DelayTime:create(1)
        self.starLevelUpState = true
        local cf = cc.CallFunc:create(function()
            self:call("closeSelf")
        end)
        local sequence = cc.Sequence:create(delay, cf)
        self:runAction(sequence)
    end
end

function StarrySkyLevelUpUI:registerEvents()
    gNotifierCenter:listen("starry_sky_star_base_updated", self.refreshStarData, self)
    gNotifierCenter:listen("starry_sky_field_data_fetched", self.onGetStarFieldData, self)
    registerScriptObserver(self, self.updateLevelUpBtn, PAYMENT_COMMAND_RETURN)
end

function StarrySkyLevelUpUI:unregisterEvents()
    gNotifierCenter:ignore("starry_sky_star_base_updated", self.refreshStarData, self)
    gNotifierCenter:ignore("starry_sky_field_data_fetched", self.onGetStarFieldData, self)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function StarrySkyLevelUpUI:onGetStarFieldData(data)
    self.starFieldData = data
end

function StarrySkyLevelUpUI:onAdvanceClicked()
    if self.starFieldData then
        local view = Drequire("game.NightCity.StarrySky.view.StarrySkyStarLevelExplainUINew"):create(self.starFieldData)
        PopupViewController:addPopupView(view)
    end
end

function StarrySkyLevelUpUI:initTableView()
    local size = cc.Director:getInstance():getVisibleSize()
    local x, y = self.ui.m_pLevelupDetailNode:getPosition()
    local top = y - 120
    local bottom = 10
    self.ui.m_pTableViewNode:setPositionY((top + bottom)/2)
    self.ui.m_pTableViewNode:setContentSize(cc.size(size.width, top-bottom))

    self.m_tableView = cc.TableView:create(cc.size(size.width, top-bottom))
    self.m_tableView:setAnchorPoint(0.5, 0.5)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_pTableViewNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function StarrySkyLevelUpUI:cellSizeForTable(tab, idx)
    return 640, 200
end

function StarrySkyLevelUpUI:tableCellAtIndex(tab, idx)
    idx = idx + 1

    local starBaseModel = StarrySkyController.getInstance():getStarBaseModel()
    local starConfig = starBaseModel:getStarBaseConfig(self.starData.baseId)
    local upgradeGroup = {starConfig.upgrade_brightness, starConfig.upgrade_speed, starConfig.upgrade_distance}

    local cell = tab:dequeueCell()
    if not cell then
        cell = StarrySkyAttributeCell:create(function(index, proType)
            StarrySkyController.getInstance():reqStarProLevelUp(self.starData.baseId, proType)
        end)
    end
    cell:refreshCell(idx, self.starData.level, self.starData.proArr, upgradeGroup[idx])
    return cell
end

function StarrySkyLevelUpUI:numberOfCellsInTableView(tab)
    return 3
end

function StarrySkyLevelUpUI:onReturnButtonClicked()
    self:call("closeSelf")
end

function StarrySkyLevelUpUI:onHelpClicked()
    LuaController:call("showFAQ", StarrySkyController.faqID)
end

function StarrySkyLevelUpUI:onLevelUpClicked()
    StarrySkyController.getInstance():reqStarLevelUpOneKey(self.starData.baseId)
end

return StarrySkyLevelUpUI