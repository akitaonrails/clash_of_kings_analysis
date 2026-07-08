-- 七日等活动用：龙 Buff 预览（满级/满强化配表数据），UI 使用 SevenDayDragonBuffView_ui + SevenDayDragonBuffView.ccbi
local SevenDayDragonBuffView = class("SevenDayDragonBuffView", function()
    return PopupBaseView:call("create")
end)

SevenDayDragonBuffView.__index = SevenDayDragonBuffView

local dragonXmlData = CCCommonUtilsForLua:getGroupByKey("dragonDetails")

local DragonColor = {
    [1] = "BG_zhuangbeikuang_bai.png",
    [2] = "BG_zhuangbeikuang_lv.png",
    [3] = "BG_zhuangbeikuang_lan.png",
    [4] = "BG_zhuangbeikuang_zi.png",
    [5] = "BG_zhuangbeikuang_cheng.png",
    [6] = "BG_zhuangbeikuang_jin.png",
}

---@param baseId string|number 龙模板 id（dragon_base / dragon_talent 的 dragon_id）
local function findMaxDragonNewItemId(baseId)
    local xml = CCCommonUtilsForLua:getGroupByKey("dragon_new")
    if not xml then
        return nil
    end
    local bid = tostring(baseId)
    for _, row in pairs(xml) do
        if tostring(row.base_id or "") == bid then
            local nextId = row.nextLevelItemId
            if nextId == nil or tostring(nextId) == "" or tostring(nextId) == "0" then
                return tostring(row.id)
            end
        end
    end
    return nil
end

---@param baseId string|number
local function readDragonBaseSkillPipe(baseId)
    local s = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", tostring(baseId), "skill")
    if s == nil or s == "" then
        s = CCCommonUtilsForLua:call("getPropById", tostring(baseId), "skill")
    end
    if s == nil or s == "" then
        return {}
    end
    return string.split(s, "|") or {}
end

--- 无 uuid 或养成未同步时，getSingleDragonPower 常为 0（power_summary 里龙基底段为 0、技能段依赖实例技能 uuid）。
--- 用 dragon_base 技能列表按满级 + 满强化档位走 getDragonSkillPower 估算，仅作预览展示。
local function estimatePreviewDragonSkillPower(baseId)
    local sum = 0
    for _, s in ipairs(readDragonBaseSkillPipe(baseId)) do
        local skillId = string.trim(s or "")
        if skillId ~= "" then
            local skType = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "type")) or 0
            if skType ~= 2 then
                local maxSkillLv = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "maxlv")) or 1
                local buffTbl = DragonActiveSkillManager.getInstance():processStrenBuff(skillId) or {}
                local boostMax = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "boost_level")) or 0
                local strenLevel = #buffTbl
                if boostMax > 0 then
                    strenLevel = math.min(strenLevel, boostMax)
                end
                sum = sum + (tonumber(DragonController:getDragonSkillPower(skillId, strenLevel, maxSkillLv)) or 0)
            end
        end
    end
    return sum
end

---天赋满级：不依赖 uuid；按 dragon_talent + maxLevel 用 getConfTalentDesc 生成一行一条（与原版聚合略异，避免误合并）
local function collectMaxTalentRows(dragonId)
    local mgr = DragonActiveSkillManagerNew.getInstance()
    local talantIds = mgr:getTalentIds(dragonId)
    if not talantIds then
        return {}
    end
    local out = {}
    for _, talentId in pairs(talantIds) do
        local type21 = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", talentId, "type"))
        if type21 == 21 then
            local maxLv = tostring(mgr:getTalentMaxLevel(dragonId, talentId) or "0")
            if tonumber(maxLv) > 0 and mgr.config and mgr.config[dragonId] and mgr.config[dragonId][talentId] then
                local conf = mgr.config[dragonId][talentId]
                if conf[maxLv] then
                    local text = mgr:getConfTalentDesc(conf, maxLv)
                    if text and text ~= "" then
                        out[#out + 1] = { type = 1, area = 2, des = text, value = "" }
                    end
                end
            end
        end
    end
    return out
end

function SevenDayDragonBuffView:create(baseId, viewSize)
    local view = SevenDayDragonBuffView.new()
    -- 战力小图标在 DragonSkill_face.plist；从活动界面打开时未必已加载（龙洞会预载）
    CCLoadSprite:call("loadDynamicResourceByName", "DragonSkill_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Equipment2025_face")
    view.actCtl = require("game.NewDragon.NewDragon_V2.DragonSkillSuitControler").getInstance()
    Drequire("game.activity.seven_day_sign_in.SevenDayDragonBuffView_ui"):create(view, 0, viewSize)
    if view:initView(baseId) then
        return view
    end
    return nil
end

function SevenDayDragonBuffView:initView(baseId)
    self.m_baseId = tostring(baseId or "")
    self.dragonId = self.m_baseId
    self.CELL_NUM = 3
    self.CELL_H = 53

    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

    if self.m_baseId == "" then
        return false
    end

    local maxItemId = findMaxDragonNewItemId(self.m_baseId)
    if not maxItemId then
        return false
    end
    self.m_maxItemId = maxItemId

    local nameKey = CCCommonUtilsForLua:call("getNameById", self.m_baseId)
    local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", self.m_baseId)
    local displayName = nameKey
    if dragonInfo then
        local nick = dragonInfo:call("getNickName")
        if nick and nick ~= "" then
            displayName = nick
        end
    end
    if self.ui.m_nameTxt then
        self.ui.m_nameTxt:setString(displayName)
    end
    if self.ui.m_titleTxt then
        self.ui.m_titleTxt:setString(displayName)
    end

    -- 优先服务端记录的龙战力；新战力公式依赖 uuid 技能实例，未养成时多为 0；再退回「满技能」配表估算
    local fromServer = 0
    if dragonInfo then
        fromServer = tonumber(dragonInfo:call("getPower")) or 0
    end
    local fromFormula = 0
    if dragonInfo and PowerCtrl:getInstance():isOpenDragonPower() then
        fromFormula = tonumber(DragonController:getSingleDragonPower(dragonInfo)) or 0
    end
    local pShow = math.max(fromServer, fromFormula)
    if pShow <= 0 then
        pShow = estimatePreviewDragonSkillPower(self.m_baseId)
    end
    if pShow > 0 then
        self.ui.m_powerTxt:setString(CC_CMDITOA(pShow))
    else
        self.ui.m_powerTxt:setString(CC_CMDITOA(396211))
    end

    -- 战力图标：依赖 DragonSkill_face；CCB 里多为 m_nodePower 下子精灵（m_pSprite77 可能未导出到 ui）
    if self.ui.m_nodePower then
        self.ui.m_nodePower:setVisible(true)
        CCLoadSprite:call("loadDynamicResourceByName", "DragonSkill_face")
        local sf = CCLoadSprite:call("getSF", "longjineng_icon_zhanli.png")
        if sf then
            if self.ui.m_pSprite77 and self.ui.m_pSprite77.setDisplayFrame then
                self.ui.m_pSprite77:setDisplayFrame(sf)
                self.ui.m_pSprite77:setVisible(true)
            else
                local kids = self.ui.m_nodePower:getChildren() or {}
                for i = 1, #kids do
                    local ch = kids[i]
                    if ch and ch.setDisplayFrame then
                        local ok = pcall(function()
                            ch:setDisplayFrame(sf)
                            ch:setVisible(true)
                        end)
                        if ok then
                            break
                        end
                    end
                end
            end
        end
    end
    local maxLv = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_new", maxItemId, "level")) or 0
    if maxLv > 0 then
        self.ui.m_levelTxt:setString("Lv." .. tostring(maxLv))
    else
        self.ui.m_levelTxt:setString("MAX")
    end

    -- 头像：有实例时与 DragonBuffView 一致用 getHeadPic；否则用 dragon_base.head_icon（表内多为无后缀资源名）
    local headPic = nil
    if dragonInfo then
        headPic = dragonInfo:call("getHeadPic")
    end
    if headPic == nil or headPic == "" then
        headPic = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", self.m_baseId, "head_icon")
        if headPic == nil or headPic == "" then
            headPic = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "head_icon")
        end
        if headPic and headPic ~= "" then
            local hasExt = string.find(headPic, ".png", 1, true) or string.find(headPic, ".jpg", 1, true)
            if not hasExt then
                headPic = headPic .. ".png"
            end
        end
    end
    if self.ui.m_head and headPic and headPic ~= "" then
        self.ui.m_head:removeAllChildren()
        local spritePic = CCLoadSprite:call("createSprite", headPic)
        spritePic:setScale(0.8)
        if spritePic then
            self.ui.m_head:addChild(spritePic)
        end
    end

    local color = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", self.m_baseId, "color")) or 0
    local sprBG = DragonColor[color + 1]
    if sprBG then
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprBG)
        if sf then
            self.ui.m_colorBg:setSpriteFrame(sf)
        end
    end

    self.ui.m_stateTxt:setString(getLang("153591"))

    local temp = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_new", maxItemId, "attack"))
    temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhancePlus)
        + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhance)
    self.ui.m_AttackLabel:setString(string.format("%s: %s", getLang("9200433"), CC_CMDITOA(temp)))

    temp = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_new", maxItemId, "crit_rate"))
    temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
    self.ui.m_DoubleLabel:setString(string.format("%s: %s%%", getLang("4200056"), CC_CMDITOA(temp)))

    temp = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_new", maxItemId, "crit_damage"))
    temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritDamageEnhance)
    self.ui.m_ValueLabel:setString(string.format("%s: %s%%", getLang("4200057"), CC_CMDITOA(temp)))

    self.ui.m_gradeSpr:setVisible(false)
    local showLv = maxLv > 0 and maxLv or 1
    if DragonConfig:isUpgradeOpen(self.m_baseId, showLv) then
        self.ui.m_gradeSpr:setVisible(true)
        self.ui.m_gradeLabel:setString(getLang("4200151"))
    end

    self.skillData = nil
    self.taltanData = nil
    self.arrSuitEffect = nil
    self:getBuffData()
    self:setGreenHide()
    return true
end

function SevenDayDragonBuffView:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function SevenDayDragonBuffView:onBackCommon()
    self:playClickSound()
    self:call("closeSelf")
end


function SevenDayDragonBuffView:setGreenHide()
    if isFunOpenByKey("onNostalgicDragon") then
        self.ui.m_AttackLabel:setVisible(false)
        self.ui.m_DoubleLabel:setVisible(false)
        self.ui.m_ValueLabel:setVisible(false)
    end
end

function SevenDayDragonBuffView:getBuffData()
    self.skillData = {}
    self.taltanData = collectMaxTalentRows(self.dragonId)

    local skillItemIdsForSuit = {}
    local skillTable = readDragonBaseSkillPipe(self.m_baseId)
    for i = 1, #skillTable do
        local skillId = string.trim(skillTable[i] or "")
        if skillId ~= "" then
            local skType = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "type")) or 0
            if skType ~= 2 then
                local maxSkillLv = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "maxlv")) or 1
                local descDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "desc")
                local descNum = DragonController:getDragonSkillDescValue(skillId, maxSkillLv, true, true)
                local text = getLang(descDialog)
                local val = descNum
                local buffTbl = DragonActiveSkillManager.getInstance():processStrenBuff(skillId) or {}
                local boostMax = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "boost_level")) or 0
                local strenLevel = #buffTbl
                if boostMax > 0 then
                    strenLevel = math.min(strenLevel, boostMax)
                end
                if strenLevel > 0 and #buffTbl > 0 then
                    local currentBuff = buffTbl[strenLevel]
                    for k, v in pairs(currentBuff or {}) do
                        if k == descDialog then
                            local showPer = string.find(descNum, "%%") and "%" or ""
                            local tmp_descNum = string.gsub(descNum, "%%", "")
                            local vv = string.gsub(v, "%%", "")
                            local value = atoi(tmp_descNum) + atoi(vv)
                            text = getLang(descDialog)
                            val = tostring(value) .. showPer
                        end
                    end
                end
                -- 仅七日预览：技能数值前标 (max)，不改 DragonBuffView / DragonBuffCellNew
                local valShow = val
                if valShow == nil or tostring(valShow) == "" then
                    valShow = "(max)"
                else
                    valShow = "(max) " .. tostring(valShow)
                end
                self.skillData[#self.skillData + 1] = { type = 1, area = 1, des = text, value = valShow }
                skillItemIdsForSuit[#skillItemIdsForSuit + 1] = skillId
            end
        end
    end

    self:updateSuitDataBySkillItemIds(skillItemIdsForSuit)

    self.checkNodes = {}
    self.posInfo = {}
    self.group = {}
    self.groupName = {}
    if self.skillData and #self.skillData > 0 then
        table.insert(self.group, self.skillData)
        table.insert(self.groupName, "164820")
    end
    if self.arrSuitEffect and #self.arrSuitEffect > 0 then
        table.insert(self.group, self.arrSuitEffect)
        table.insert(self.groupName, "190000")
    end
    if self.taltanData and #self.taltanData > 0 then
        table.insert(self.group, self.taltanData)
        table.insert(self.groupName, "4200148")
    end

    for i, v in ipairs(self.group) do
        table.insert(self.checkNodes, self.ui["m_arrow" .. i])
        self.posInfo[i] = {
            titleH = self.CELL_H,
            allH = self.CELL_H,
            state = 1,
            name = self.groupName[i],
        }
        local height = self:setEffect(i, v)
        self.posInfo[i].allH = height
    end

    self:setScrollView()
    local function sortData(a, b)
        if a.area ~= b.area then
            return a.area > b.area
        else
            return a.type > b.type
        end
    end
    if self.skillData then
        table.sort(self.skillData, sortData)
    end
    if self.taltanData then
        table.sort(self.taltanData, sortData)
    end
end

function SevenDayDragonBuffView:setEffect(idx, data)
    local cellHeight = 0
    local txtHeight = 40
    if #data > 0 then
        cellHeight = self.CELL_H + #data * txtHeight + 10
        self.ui["m_nodeBuff" .. idx]:setVisible(true)
        self.ui["m_spr9Bg" .. idx]:setPreferredSize(cc.size(600, cellHeight))
        self.ui["m_lblTitle" .. idx]:setString(getLang(self.groupName[idx]))
        self.ui["m_nodeBuffList" .. idx]:removeAllChildren()
        for j, v in ipairs(data) do
            local cell = Drequire("game.NewDragon.NewDragon_V2.DragonBuffCellNew"):create()
            cell:setAnchorPoint(ccp(0, 1))
            cell:setPosition(ccp(0, self.ui["m_nodeBuffList" .. idx]:getContentSize().height - j * txtHeight))
            cell:refreshData(v)
            self.ui["m_nodeBuffList" .. idx]:addChild(cell)
        end
    else
        self.ui["m_nodeBuff" .. idx]:setVisible(false)
    end
    return cellHeight
end

---套装：入参为 dragon_skill 道具 id 列表；预览视为满激活（不按技能7 CD 剔除）
function SevenDayDragonBuffView:updateSuitDataBySkillItemIds(skillItemIds)
    local arrSuitId = {}
    for _, skillId in ipairs(skillItemIds or {}) do
        if skillId and skillId ~= "" then
            local dragonSkillSuitId = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "dragon_skill_suit_id")
            if dragonSkillSuitId ~= nil and dragonSkillSuitId ~= "" then
                local isFind = false
                for j, v1 in ipairs(arrSuitId) do
                    if arrSuitId[j].suitId == dragonSkillSuitId then
                        arrSuitId[j].suitNum = arrSuitId[j].suitNum + 1
                        isFind = true
                        break
                    end
                end
                if not isFind then
                    table.insert(arrSuitId, { suitId = dragonSkillSuitId, suitNum = 1 })
                end
            end
        end
    end

    self.arrSuitEffect = {}
    for _, v in ipairs(arrSuitId) do
        local arrCfgs = self.actCtl:getSuitDataById(v.suitId)
        for _, v1 in ipairs(arrCfgs or {}) do
            if tonumber(v1.activited_num) <= tonumber(v.suitNum) then
                local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(v1.effect))
                local value1 = DataController.LuaEffectController:getEffectFormatStr(v1.effect, v1.effect_value)
                v1.des = desc
                v1.value = value1
                table.insert(self.arrSuitEffect, v1)
            end
        end
    end
end

function SevenDayDragonBuffView:initTableData()
    self.totalData = {}
    self.titleData = {}
    for _, v in pairs(dragonXmlData or {}) do
        local effectTbl = string.split(v.effect, "|")
        if #effectTbl == 1 and tonumber(v.type) == 0 then
            self.titleData[#self.titleData + 1] = { name = v.name, area = tonumber(v.area), type = tonumber(v.type) }
        else
            local value = effectTbl[2]
            if value ~= nil then
                self.totalData[tostring(value)] = {
                    buffId = v.id,
                    effect = value,
                    name = v.name,
                    buff = v.buff,
                    type = tonumber(v.type),
                    area = tonumber(v.area),
                }
            end
        end
    end
end

function SevenDayDragonBuffView:refreshView(param)
    if param == nil then
        self.ui.m_tipLabel:setString(getLang("104925", getLang("104953")))
        return
    end
    self.tableData = {}
    local tempTable = {}
    for k, v in pairs(param or {}) do
        local buffValue = v
        local td = self.totalData[tostring(k)]
        if td then
            table.insert(tempTable, {
                name = td.name,
                value = buffValue,
                area = td.area,
                type = td.type,
                buff = td.buff,
            })
        end
    end
    local function sortByAreaAndType(a, b)
        if a.area == b.area then
            return a.type < b.type
        else
            return a.area < b.area
        end
    end
    table.sort(tempTable, sortByAreaAndType)
    local now_area = nil
    for _, v in pairs(tempTable or {}) do
        local area = v.area
        if now_area == nil or now_area ~= area then
            now_area = area
            local index = nil
            for _k, _v in pairs(self.titleData or {}) do
                if now_area == _v.area then
                    index = _k
                end
            end
            if index ~= nil then
                table.insert(self.tableData, self.titleData[index])
            end
            table.insert(self.tableData, v)
        else
            table.insert(self.tableData, v)
        end
    end
    if #self.tableData > 0 then
    else
        self.ui.m_tipLabel:setString(getLang("104925", getLang("104953")))
    end
end

function SevenDayDragonBuffView:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    for _, v in ipairs(self.checkNodes or {}) do
        if isTouchInsideVis(v, x, y) then
            return true
        end
    end
end

function SevenDayDragonBuffView:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function SevenDayDragonBuffView:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    for i, v in ipairs(self.checkNodes or {}) do
        if isTouchInsideVis(v, x, y) then
            if self.ui["m_spr9Bg" .. i]:isVisible() then
                self.ui["m_spr9Bg" .. i]:setVisible(false)
                self.ui["m_nodeBuffList" .. i]:setVisible(false)
                self.ui["m_arrow" .. i]:setRotation(-90)
                self.posInfo[i].state = 0
            else
                self.ui["m_spr9Bg" .. i]:setVisible(true)
                self.ui["m_nodeBuffList" .. i]:setVisible(true)
                self.ui["m_arrow" .. i]:setRotation(90)
                self.posInfo[i].state = 1
            end
            break
        end
    end
    self:updateGroupPosition()
end

function SevenDayDragonBuffView:setScrollView()
    self.scrollView = cc.ScrollView:create()
    self.scrollView:setViewSize(self.ui.m_pScrollNode:getContentSize())
    self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.ui.m_pScrollNode:addChild(self.scrollView)
    self.nodeList = CCNode:create()
    self.scrollView:addChild(self.nodeList)
    for i = 1, #self.group do
        self.ui["m_nodeBuff" .. i]:removeFromParent()
        self.ui["m_nodeBuff" .. i]:setAnchorPoint(cc.p(0, 1))
        self.nodeList:addChild(self.ui["m_nodeBuff" .. i])
    end
    self:updateGroupPosition()
end

function SevenDayDragonBuffView:updateGroupPosition()
    local curTotalHeight = self:getCurTotalHeight()
    local curHeight = curTotalHeight
    for i, v in ipairs(self.posInfo or {}) do
        local height = 0
        if v.state == 1 then
            height = v.allH
        else
            height = v.titleH
        end
        self.ui["m_nodeBuff" .. i]:setPosition(cc.p(0, curHeight))
        curHeight = curHeight - height
    end
    self.scrollView:setContentSize(cc.size(self.ui.m_pScrollNode:getContentSize().width, curTotalHeight))
    self.scrollView:setContentOffset(cc.p(0, self.ui.m_pScrollNode:getContentSize().height - curTotalHeight))
end

function SevenDayDragonBuffView:getCurTotalHeight()
    local height = 0
    for _, v in ipairs(self.posInfo or {}) do
        if v.state == 1 then
            height = height + v.allH
        else
            height = height + v.titleH
        end
    end
    return height
end

return SevenDayDragonBuffView
