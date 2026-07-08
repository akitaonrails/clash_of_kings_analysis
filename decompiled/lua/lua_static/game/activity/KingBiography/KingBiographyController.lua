local KingBiographyController = class("KingBiographyController")
KingBiographyController.__index = KingBiographyController

-------------------------------- cmd begin --------------------------------

local GetInfo = class("KingBiographyGetInfo", LuaCommandBase)
function GetInfo:create(callback)
    local ret = GetInfo.new()
    ret.callback = callback
    ret:initWithName("kingdomBiography.info")

    Dprint("KingBiographyGetInfo cmd create!!")
    return ret
end

function GetInfo:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, false)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "KingBiographyGetInfo:handleReceive", 7)
    if self.callback then
        self.callback(tbl)
    end
end

-- 升级/直升满级
local UpgradeCardCmd = class("UpgradeCardCmd", LuaCommandBase)
function UpgradeCardCmd:create(type, index, isDirectUpgrade, callback)
    local ret = UpgradeCardCmd.new()
    local name = "kingdomBiography.activate"
    if isDirectUpgrade then
        name = "kingdomBiography.activate_max"
    end
    ret:initWithName(name)
    ret:putParam("type", CCInteger:create(tonumber(type)))
    ret:putParam("index", CCInteger:create(tonumber(index)))
    ret.callback = callback
    return ret
end

function UpgradeCardCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, false)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "UpgradeCard:handleReceive", 7)
    if self.callback then
        self.callback(tbl)
    end
    return true
end
-------------------------------- cmd end --------------------------------

local KingBiographyController_inst = nil
function KingBiographyController:getInstance(reload)
    if reload or not KingBiographyController_inst then
        KingBiographyController_inst = KingBiographyController.new()
    end
    return KingBiographyController_inst
end
function KingBiographyController:purge()
    KingBiographyController_inst = nil
end

function KingBiographyController:ctor()
    self:loadConfig()
end

function KingBiographyController:loadConfig()
    self.configList = {}
    self.configGroup = {}  -- index相同的放在一组
    local bookConfig = CCCommonUtilsForLua:getGroupByKey("kingdom_biography_book")
    local skillConfig = CCCommonUtilsForLua:getGroupByKey("kingdom_biography_skill")
    local cardConfig = CCCommonUtilsForLua:getGroupByKey("kingdom_biography_card")

    local isPageOpen = CCCommonUtilsForLua:isFunOpenByKey("kingdom_biography_page")
    for k, v in pairs(bookConfig) do
        self.configList[tonumber(v.type)] = v

        if isPageOpen then
            local groupIndex = atoi(v.index)
            if not self.configGroup[groupIndex] then
                self.configGroup[groupIndex] = {}
            end
            table.insert(self.configGroup[groupIndex], v)
        end
    end
    
    -- effect表加载提到前面
    self.effectConfigList = {}
    local effectConfig = CCCommonUtilsForLua:getGroupByKey("kingdom_biography_effect")
    for k, v in pairs(effectConfig) do
        self.effectConfigList[v.effect_ID] = v
    end

    for k, v in pairs(skillConfig) do
        local bookType = tonumber(v.type)
        local skillIndex = tonumber(v.index)
        local level = tonumber(v.level)
        if not self.configList[bookType].skills then
            self.configList[bookType].skills = {}
        end
        if not self.configList[bookType].skills[skillIndex] then
            self.configList[bookType].skills[skillIndex] = {}
        end
        self.configList[bookType].skills[skillIndex][level] = v
        if not self.configList[bookType].skillsMaxLevel then
            self.configList[bookType].skillsMaxLevel = {}
            self.configList[bookType].skillsMaxLevel[skillIndex] = level
        else
            local skillsMaxLevel = self.configList[bookType].skillsMaxLevel
            if not skillsMaxLevel[skillIndex] or skillsMaxLevel[skillIndex] < level then
                skillsMaxLevel[skillIndex] = level
            end
        end
    end

    for key, bookCfg in pairs(self.configList) do
        bookCfg.maxSkillEffects = {}
        for skillIndex, maxLevel in pairs(bookCfg.skillsMaxLevel or {}) do
            local skillCfg = bookCfg.skills[skillIndex][maxLevel]
            if skillCfg.effect_id then 
                local effectIDArr = string.split(skillCfg.effect_id, "|")
                local effectValArr = string.split(skillCfg.values, "|")
                local effects = {}
                for index, effectID in ipairs(effectIDArr) do
                    effects[effectID] = atoi(effectValArr[index])
                end
                bookCfg.maxSkillEffects[skillIndex] = self:changeEffectToEffectGroup(effects) or {}
            end
        end
    end

    for k, v in pairs(cardConfig) do
        local bookType = tonumber(v.type)
        local cardIndex = tonumber(v.index)
        if not self.configList[bookType].cards then
            self.configList[bookType].cards = {}
        end
        self.configList[bookType].cards[cardIndex] = v
    end
end

function KingBiographyController:getBookGroup(type)
    local typeNum = atoi(type)
    local config = self.configList[typeNum]
    if self.configGroup and config then
        return self.configGroup[tonumber(config.index)]
    end
end

function KingBiographyController:doReqData()
    GetInfo:create(
        function(data)
            self:parseBookList(data)
            self:checkTotalRedPointNum()
            XEvtTimer:post("KingBiography:refreshData")
        end
    ):send()
end

function KingBiographyController:doUpgradeCard(bookType, cardIndex, isDirectUpgrade, callBack)
    local function cbFunc(tbl)
        if callBack then callBack(tbl) end
        if tbl.biography then
            self:parseABook(tbl.biography)
        end
        self:checkTotalRedPointNum()
        local data = {
            isDirectUpgrade = isDirectUpgrade,
            bookType = bookType,
            cardIndex = cardIndex
        }
        local dict = luaToDict(data)
        CCSafeNotificationCenter:postNotification("KingBiography:upgradeCard", dict)
    end

    local cmd = UpgradeCardCmd:create(bookType, cardIndex, isDirectUpgrade, cbFunc)
    cmd:send()
end

function KingBiographyController:parseBookList(list)
    if list.biographies and #list.biographies > 0 then
        for k, v in pairs(list.biographies) do
            self:parseABook(v)
        end
    end
end

function KingBiographyController:parseABook(tbl)
    local type = tbl.type -- tonumber()
    if not self.bookDataList then
        self.bookDataList = {}
    end
    self.bookDataList[tonumber(type)] = tbl
end

function KingBiographyController:checkTotalRedPointNum()
    if not self.bookDataList then
        return
    end
    local bookList = self:getBookList()

    local redPointMap = {}
    local total = 0
    for k, v in pairs(bookList) do
        local book = self:getBookDetail(v)
        local count = 0
        for k2, v2 in pairs(book.data and book.data.cards or {}) do
            if v2.next_config and v2.next_config.need then
                local arr = v2.next_config.need:split(";")
                if #arr == 2 then
                    local needId = tonumber(arr[1]) or 0
                    local needCount = tonumber(arr[2]) or 0

                    local _tInfo = ToolController:call("getToolInfoByIdForLua", needId)
                    if _tInfo then
                        local hasCount = _tInfo:call("getCNT")
                        if hasCount >= needCount then
                            redPointMap["card_" .. book.data.type .. "_" .. v2.index] = 1
                            count = count + 1
                        end
                    end
                end
            end
        end
        total = total + count
        redPointMap["book_" .. book.data.type] = count
    end
    redPointMap["total"] = total

    self.redPointMap = redPointMap
end

function KingBiographyController:getTotalRedPointCount()
    self:checkTotalRedPointNum()
    if not self.redPointMap then
        return 0
    end
    return self.redPointMap.total or 0
end

function KingBiographyController:getBookRedPointCount(bookType)
    if not self.redPointMap then
        return 0
    end
    return self.redPointMap["book_" .. bookType] or 0
end

function KingBiographyController:getCardRedPointCount(bookType, cardIndex)
    if not self.redPointMap then
        return 0
    end
    return self.redPointMap["card_" .. bookType .. "_" .. cardIndex] or 0
end

function KingBiographyController:getBookList()
    local list = {}
    for k, v in pairs(self.bookDataList or {}) do
        table.insert(list, v.type)
    end
    table.sort(
        list,
        function(a, b)
            -- 按配置中order排序
            local aC = self.configList[tonumber(a)]
            local bC = self.configList[tonumber(b)]
            if not aC or not bC then
                -- 没下到配置
                return a<b
            end
            return tonumber(aC.order or aC.type) < tonumber(bC.order or bC.type)
        end
    )
    return list
end

function KingBiographyController:getBookConfigId(bookType)
    local cfg = self.configList[tonumber(bookType)]
    return cfg and cfg.id or nil
end

function KingBiographyController:getBookDetail(bookType)
    bookType = tonumber(bookType)
    local data = self.bookDataList and self.bookDataList[bookType]
    if not data then
        return
    end
    return {
        data = data,
        type = bookType,
        xml = self.configList[bookType]
    }
end

function KingBiographyController:getCardDetail(bookType, cardIndex)
    cardIndex = tonumber(cardIndex)
    local bookDetail = self:getBookDetail(bookType)
    local data
    if bookDetail and bookDetail.data then
        for k, v in pairs(bookDetail.data.cards or {}) do
            if tonumber(v.index) == tonumber(cardIndex) then
                data = v
                break
            end
        end
    end
    if not data then
        return
    end
    local config
    if bookDetail.xml and bookDetail.xml.cards then
        config = bookDetail.xml.cards[cardIndex]
    end
    return {
        data = data,
        xml = config
    }
end

function KingBiographyController:getSkillDetail(bookType, skillIndex, level)
    skillIndex = tonumber(skillIndex)
    local bookDetail = self:getBookDetail(bookType)
    local data
    if bookDetail and bookDetail.data then
        for k, v in pairs(bookDetail.data.skills or {}) do
            if tonumber(v.index) == tonumber(skillIndex) then
                data = v
                break
            end
        end
    end
    if not data then
        return
    end
    level = level or data.config and tonumber(data.config.level) or 0
    local config
    if bookDetail.xml and bookDetail.xml.skills then
        config = bookDetail.xml.skills[skillIndex] and bookDetail.xml.skills[skillIndex][level]
    end
    return {
        data = data,
        xml = config
    }
end

function KingBiographyController:changeEffectToEffectGroup(effects)
    if not effects then
        return
    end
    local ret = {}
    local keys = {}
    for k, v in pairs(self.effectConfigList) do
        table.insert(keys, k)
    end

    table.sort(keys)

    effects = clone(effects) -- dictToLuaTable(luaToDict(effects))

    for _, v in ipairs(keys) do
        if #v > 0 then
            local arr = v:split("|")
            local group = {}
            for _, v2 in ipairs(arr) do
                local value = effects[v2] or effects[tonumber(v2)] or 0
                if tonumber(value) < 0.001 then
                    value = 0
                end
                table.insert(group, tonumber(value))
            end
            local minValue = math.min(unpack(group))
            if minValue > 0 then
                ret[v] = minValue
                for _, v2 in ipairs(arr) do
                    if effects[v2] then
                        effects[v2] = tonumber(effects[v2]) - minValue
                    elseif effects[tonumber(v2)] then
                        effects[tonumber(v2)] = tonumber(effects[tonumber(v2)]) - minValue
                    end
                end
            end
        end
    end
    return ret
end

function KingBiographyController:getDialogByEffId(effId, effValue, gray)
    -- local dialogId = self.ctl:getDialogByEffId(effId)
    local config = self.effectConfigList[effId]
    if not config then
        return
    end
    if tonumber(config.type) == 1 then
        effValue = "" .. effValue .. "%"
    end
    local text = getLang(config.text_ID, effValue)
    local color
    if gray then
        color = cc.c3b(0xa0, 0xa0, 0xa0)
    else
        color = cc.c3b(0x23, 0xb8, 0x26)
    end

    return {
        text = text,
        color = color,
        type = tonumber(config.type)
    }
end

function KingBiographyController:getCardEffDialog(bookType, cardIndex, level)
    cardIndex = tonumber(cardIndex)
    level = tonumber(level)
    local cardDetail = self:getCardDetail(bookType, cardIndex)
    if
        not cardDetail or not cardDetail.xml or not cardDetail.xml.total_effect_dialog or
            not cardDetail.xml.upgrade_value
     then
        return ""
    end
    
    local everyUpgradeValue = string.split(cardDetail.xml.upgrade_value,";")
    local everyUpgradePercent = string.split(cardDetail.xml.upgrade_percent,";")
    local param = {}
    for i, v in ipairs(everyUpgradeValue) do
        if v ~= "" then
            local value = 0
            value = value + level * tonumber(v)
            if everyUpgradePercent[i] and everyUpgradePercent[i]== "1" then
               value =  value .. "%"
            end
            param[i] = value
        end
    end


    return getLang(cardDetail.xml.total_effect_dialog, unpack(param))
end

function KingBiographyController:getSkillEffDialog(bookType, skillIndex, level)
    skillIndex = tonumber(skillIndex)
    level = tonumber(level)
    local skillDetail = self:getSkillDetail(bookType, skillIndex, level)
    if skillDetail and skillDetail.xml and skillDetail.xml.current_effect_dialog then
        local params = {}
        for i = 0, 4 do
            if skillDetail.xml["effect_value" .. i] and skillDetail.xml["effect_value" .. i] ~= "" then
                local val = skillDetail.xml["effect_value" .. i]
                if tonumber(skillDetail.xml["effect_type" .. i]) == 1 then
                    val = val .. "%"
                end
                table.insert(params, val)
            else
                table.insert(params, "")
            end
        end
        return getLang(skillDetail.xml.current_effect_dialog, params[1], params[2], params[3], params[4], params[5])
    else
        return ""
    end
end

-- 获取列王单卡战力
function KingBiographyController:getBookCardPower(detailData)
    -- local power = 0
    -- local cardId = detailData.config and detailData.config.id or ""
    -- if cardId == "" then
    --     cardId = detailData.next_config and detailData.next_config.id or ""
    -- end
    -- if detailData.config and detailData.config.power then
    --     power = tonumber(detailData.config.power)
    -- end
    -- return power

    local cardId = detailData.config and detailData.config.id or ""
	local summary = PowerCtrl:getInstance():getSummary("All_Biography")
    local array = {}
    table.insert(array, {
        id = cardId,
    })
	local power = summary:summary(array)
	return power
end

-- 获取列王单本书战力
function KingBiographyController:getBookPower(bookType)
    -- local bookDetail = self:getBookDetail(bookType)
    -- local power = 0
    -- if bookDetail and bookDetail.data then
    --     for k, v in pairs(bookDetail.data.cards or {}) do
    --         power = power + self:getBookCardPower(v)
    --     end
    -- end
    -- return power
	local summary = PowerCtrl:getInstance():getSummary("All_Biography")
	local power = summary:summaryBook(bookType)
	return power
end

-- 获取列王书总战力
function KingBiographyController:getTotalBookPower()
    local power = 0
    for k, v in pairs(self.bookDataList or {}) do
        power = power + self:getBookPower(v.type)
    end
    return power
end

function KingBiographyController:addAndUpdatePower(node, powerNum, lbColor)
    local bg = node:getChildByTag(1)
    if not bg then
        local bgframe = cc.SpriteFrameCache:getInstance():getSpriteFrame("Common666_zhandoulidi.png")
        bg = cc.Sprite:createWithSpriteFrame(bgframe)
        node:addChild(bg,1,1)
    end
    local iconScale = 0.7
    local icon = node:getChildByTag(2)
    if not icon then
        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("Common666_zhandouli.png")
        icon = cc.Sprite:createWithSpriteFrame(frame)
        icon:setScale(iconScale)
        icon:setAnchorPoint(0,0.5)
        node:addChild(icon,1,2)
    end
    local label = node:getChildByTag(3)
    if not label then
        label = cc.Label:createWithSystemFont(CC_CMDITOA(powerNum), "Helvetica", 18, cc.size(0.0,0))
        label:setColor(lbColor or cc.c3b(240,218,96))
        label:setAnchorPoint(1,0.5)
        node:addChild(label,1,3)
    end

    label:setString(CC_CMDITOA(powerNum))
    local iconSizeW = icon and icon:getContentSize().width * iconScale or 0
    local lbWidth = label and label:getContentSize().width or 0
    local totalWidth = iconSizeW + 10 + lbWidth
    label:setPosition(totalWidth*0.5,0)
    icon:setPosition(-totalWidth*0.5,0)

    return node
end

function KingBiographyController.isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("kingdom_biography") then
        local resname = "kings_biography_face"
        CCLoadSprite:call("loadDynamicResourceByName", resname)
        CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_bg_face")
        if DynamicResourceController2:call("checkDynamicResource", resname) == true then
            return true
        end
    end
    return false
end

function KingBiographyController.isRealOpen()
    return  CCCommonUtilsForLua:isFunOpenByKey("kingdom_biography") 
end

function KingBiographyController.createKingBiographyView()
    if KingBiographyController.isOpen() then
        local view = Drequire("game.activity.KingBiography.KingBiographyView"):create()
        if view then
            PopupViewController:call("addPopupInView", view)
        end
    end
end

function KingBiographyController.createKingBiographyRotate()
    local view = Drequire("game.hero.NewUI.HeroGetRotateView"):create("41042001", "biography_type")
    if view then
        PopupViewController:call("addPopupInView", view)
    end
end

function KingBiographyController:checkLevelOptiOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("biograpy_card_level_optimization_open") 
end

function KingBiographyController:checkBiographyPowerOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("kingdom_biography_power_show") 
end

function KingBiographyController:checkLongPressOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("long_press_operation") 
end

return KingBiographyController
