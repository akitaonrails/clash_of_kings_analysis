--[[
    EquipmentSmeltView
    装备熔炼界面
--]]

local equipColorStr = {
    "119043",
    "119044",
    "119045",
    "119046",
    "119047",
    "119048"
}

local equipSuitStr = {
    "161026", -- 161026=套装
    "119012", -- 119012=锻造装备
}

local SmeltSelType = {
    SMELT_EQUIP    = 1,
    SMELT_MATERIAL = 2,
}


local EquipmentSmeltView = class("EquipmentSmeltView", PopupBaseView)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentSmeltView:create()
    -- cclog("EquipmentSmeltView:create %s",debug.traceback())
    local view = EquipmentSmeltView.new()
    Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltView_ui"):create(view)
    if view:initView() then
        return view
    end
    return nil
end

function EquipmentSmeltView:initView()
	if FunOpenController:isUnlock("fun_meltingFurnace", true) == false then
		return false
	end
    CCLoadSprite:doResourceByCommonIndex(4, true)
    CCLoadSprite:doResourceByCommonIndex(11, true)
    CCLoadSprite:doResourceByCommonIndex(306, true)
    CCLoadSprite:doResourceByCommonIndex(100, true)
    CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_GOODS)
    CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero")
    CCLoadSprite:call("loadDynamicResourceByName", "equipment")
    CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGem_face")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
    
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_mateBtn, getLang("119026"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_equiBtn, getLang("119027"))

    self:registerTouchFuncs()

    CCCommonUtilsForLua:call("createGoodsIcon", 36005788, self.ui.m_coinIcon1, CCSizeMake(50, 50))
    CCCommonUtilsForLua:call("createGoodsIcon", 36005789, self.ui.m_coinIcon2, CCSizeMake(50, 50))

    self.m_filterTabs = {color = {}, suit = {}}
    self:initValidList()
    self:initRateData()

    self.m_originMaterialData = {}
    self.m_originEquipData = {}

    -- 添加列表
    local delegate = {}
    delegate.gridAtIndex              = function(tab, idx)  return self:gridAtIndex(tab, idx)           end
    delegate.numberOfCellsInTableView = function(tab)       return self:numberOfCellsInTableView(tab)   end
    delegate.numberOfGridsInCell      = function(tab)       return self:numberOfGridsInCell(tab)        end
    delegate.gridSizeForTable         = function(tab, idx)  return self:cellSizeForTable(tab, idx)      end

    self.m_tableView = require("game.utility.TableViewMultiCol").new(self.ui.m_infoList:getContentSize())
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.m_tableView:setSwallowsTouches(true)
    self.ui.m_infoList:addChild(self.m_tableView)
    self.m_tableView:setPosition(cc.p(0, 0))
    self.m_tableView:setAnchorPoint(cc.p(0, 0))
    
    self.m_page = SmeltSelType.SMELT_MATERIAL
    self.m_page = SmeltSelType.SMELT_MATERIAL
    self.ui.m_onekeyBtn:setVisible(false)
    self.ui.m_smeltBtn:setVisible(false)
    self.ui.m_equiBtn:setEnabled(self.m_page == SmeltSelType.SMELT_MATERIAL)
    self.ui.m_mateBtn:setEnabled(self.m_page == SmeltSelType.SMELT_EQUIP)
    
    for i = 1, 4 do
        local particle1 = ParticleController:call("createParticle", "UiFire_"..tostring(i))
        self.ui.m_fireNode1:addChild(particle1)
        
        local particle2 = ParticleController:call("createParticle", "UiFire_"..tostring(i))
        self.ui.m_fireNode2:addChild(particle2)

        if i <= 2 then
            local particle3 = ParticleController:call("createParticle", "UiFire_"..tostring(i))
            self.ui.m_fireNode3:addChild(particle3)
            particle3:setScaleX(10)
            
            local particle4 = ParticleController:call("createParticle", "UiFire_"..tostring(i))
            self.ui.m_fireNode4:addChild(particle4)
            particle4:setScaleX(10)

            local particle5 = ParticleController:call("createParticle", "UiFire_"..tostring(i))
            self.ui.m_fireNode5:addChild(particle5)
            particle5:setScaleX(10)
            
            local particle6 = ParticleController:call("createParticle", "UiFire_"..tostring(i))
            self.ui.m_fireNode6:addChild(particle6)
            particle6:setScaleX(10)
        end
    end
    
    self.m_openNum = 0
    self.ui.m_selectNode:setVisible(false)

    self.m_tableData = {} -- 列表数据
    self.m_selectData = {} -- 选中内容

    self:resetFilter()
    return true
end

function EquipmentSmeltView:resetFilter()
    -- 默认都选中
    for i = 1, #equipSuitStr do
        self.ui['m_lSelectSprite'..i]:setVisible(true)
        self.m_filterTabs.suit[i] = true
    end

    for i = 1, #equipColorStr do
        self.ui['m_rSelectSprite'..i]:setVisible(true)
        self.m_filterTabs.color[i] = true
    end

    self.ui.m_allSelectSprite:setVisible(true)
end

function EquipmentSmeltView:initRateData()
    self.m_randomRateList = {}
    self.m_strengthRateList = {}

    -- 随机属性加成
    local randomRateTemp = splitString(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "equipment_smelt", "k2"), ";")
    for index, value in ipairs(randomRateTemp) do
        self.m_randomRateList[index] = atoi(value)
    end

    -- 强化加成
    local strengthRateTemp = splitString(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "equipment_smelt", "k1"), ";")
    for index, value in ipairs(strengthRateTemp) do
        self.m_strengthRateList[index] = atoi(value)
    end

    self.m_maxSelectCount = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "equipment_smelt", "k3"))
end

function EquipmentSmeltView:initValidList()
    local data = CCCommonUtilsForLua:getGroupByKey("equipment_smelt")
    self.m_equipValidList = {}
    self.m_materialValidList = {}

    for key, value in pairs(data) do
        local type = atoi(value.type)
        if type == 1 then
            local equipVec = string.split(value.smelt_equipment, ";")
            for index, equipValue in ipairs(equipVec) do
                local equipID = atoi(equipValue)
                self.m_equipValidList[equipID] = {
                    equipID    = equipID,
                    goods_id   = value.goods_id,
                    num        = value.num,
                    strengthen = atoi(value.strengthen),
                    type       = type,
                }
            end
        elseif type == 2 then
            local equipVec = string.split(value.smelt_equipment, ";")
            for index, matValue in ipairs(equipVec) do
                local materialID = atoi(matValue)
                self.m_materialValidList[materialID] = {
                    materialID = materialID,
                    goods_id   = value.goods_id,
                    num        = value.num,
                    -- strengthen = atoi(value.strengthen),
                    type       = type,
                }
            end
        end
    end
end

function EquipmentSmeltView:onEnter()
    self:setTitleName(getLang("10200312")) -- 10200312=熔炼炉
    registerScriptObserver(self, self.changeMateCnt,    "msg.mate.crt.end")
    registerScriptObserver(self, self.showSmeltResult,  "EquipmentSmeltView:showSmeltResult")
    registerScriptObserver(self, self.updateCoinCount,  MSG_TOOL_FUSE)

    self:showActNode()

    -- 默认全部选中
    self.m_filteredColor = CCUserDefault:sharedUserDefault():getIntegerForKey("EQUIPMENT_SMELT_FILTERED_COLOR", -1)
    self.m_filteredSite = CCUserDefault:sharedUserDefault():getIntegerForKey("EQUIPMENT_SMELT_FILTERED_SITE", -1)
    self.ui.m_selectNode:setVisible(false)
    
    if self.m_openNum == 0 then
        self:refreshView()
    else
        self:refreshData()
    end
    self.m_openNum = self.m_openNum + 1
end

function EquipmentSmeltView:onExit()
    unregisterScriptObserver(self, "msg.mate.crt.end")
    unregisterScriptObserver(self, "EquipmentSmeltView:showSmeltResult")
    unregisterScriptObserver(self, MSG_TOOL_FUSE)
    self:removeScheduler()
end

function EquipmentSmeltView:showActNode()
    self.ui.m_actNode:setVisible(false)
    if not isCrossServerNow() then -- 跨服不可以看到
        local obj = ActivityController:call("getActObj", "57567")
        if obj then
            local nowtime = tonumber(GlobalData:call("getWorldTime"))
            local sT = tonumber(obj:getProperty("startTime")) or 0
            local eT = tonumber(obj:getProperty("endTime")) or 0
            if nowtime >= sT and nowtime < eT then
                self.ui.m_actNode:setVisible(true)
                self.ui.m_actName:setString(getLang("10200306")) -- 10200306=天使军备库
                self:resetScheduler()

                -- 添加粒子效果
                if self.ui.m_actParticleNode:getChildrenCount() == 0 then
                    local tblParticle = {
                        "particle/BaoZangGlow_1.plist",
                        "particle/BaoZangGlow_2.plist",
                    }
                    for i, v in ipairs(tblParticle) do
                        local particle = ParticleController:call("createParticleForLua", v)
                        if particle then
                            self.ui.m_actParticleNode:addChild(particle)
                        end
                    end
                end
            end
        end
    end
end

function EquipmentSmeltView:onEnterFrame()
    local obj = ActivityController:call("getActObj", "57567")
    if obj then
        local nowtime = tonumber(GlobalData:call("getWorldTime"))
        local sT = tonumber(obj:getProperty("startTime")) or 0
        local eT = tonumber(obj:getProperty("endTime")) or 0
        if nowtime >= sT and nowtime < eT then
            self.ui.m_actTime:setString(CC_SECTOA(eT - nowtime))
        else
            self.ui.m_actNode:setVisible(false)
            self:removeScheduler()
        end
    end
end

function EquipmentSmeltView:resetScheduler()
    self:removeScheduler()
    self:onEnterFrame()
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 1, false)
end

function EquipmentSmeltView:removeScheduler()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function EquipmentSmeltView:updateCoinCount()
    -- 金属之心数量
    local info1 = ToolController:call("getToolInfoForLua", 36005788)
    local count1 = info1 and info1:call("getCNT") or 0
    local name1 = info1 and info1:call("getName") or ""
    self.ui.m_coinCount1:setString(name1.. " " ..tostring(count1))

    local info2 = ToolController:call("getToolInfoForLua", 36005789)
    local count2 = info2 and info2:call("getCNT") or 0
    local name2 = info2 and info2:call("getName") or ""
    self.ui.m_coinCount2:setString(name2.. " " ..tostring(count2))
end

function EquipmentSmeltView:refreshView()
    self:updateCoinCount()
    self:generateData()
    self:filterData()
    self.m_tableView:reloadData()
end

function EquipmentSmeltView:refreshData()
    self:updateCoinCount()
    local miny = self.m_tableView:minContainerOffset().y
    local pos  = self.m_tableView:getContentOffset()

    self:generateData()
    self:filterData()
    self.m_tableView:reloadData()

    local mincurry = self.m_tableView:minContainerOffset().y
    pos.y = pos.y - miny + mincurry
    self.m_tableView:setContentOffset(pos)
end

function EquipmentSmeltView:setRefreshView()
    local curoff = self.m_tableView:getContentOffset()
    self:refreshView()
    self.m_tableView:setContentOffset(curoff)
end

function EquipmentSmeltView:onYesButtonClick()
    --筛选
    self.ui.m_selectNode:setVisible(false)
    self:filterData()
    self.m_tableView:reloadData()
end

function EquipmentSmeltView:filterData()
    -- 筛选数据
    local color = self.m_filterTabs.color
    self.m_tableData = {}
    self.m_selectData = {} -- 选中内容
    if self.m_page == SmeltSelType.SMELT_EQUIP then
        local suit = self.m_filterTabs.suit
        for i, info in ipairs(self.m_originEquipData) do
            local c = info.equipData:call('getColor')
            -- local s = info.equipData:call('getSuitId')
            info.select = false
            if color[c+1] then
                if suit[1] and info.suitId > 0 then
                    table.insert(self.m_tableData, info)
                end
                if suit[2] and info.suitId == 0 then
                    table.insert(self.m_tableData, info)
                end
            end
        end
    elseif  self.m_page == SmeltSelType.SMELT_MATERIAL then
        for i, info in ipairs(self.m_originMaterialData) do
            info.select = false
            local c = info.materialData:getProperty("color")
            if color[c+1] then
                table.insert(self.m_tableData, info)
            end
        end
    end
end

function EquipmentSmeltView:generateData()
    if self.m_page == SmeltSelType.SMELT_EQUIP then
        local tableData = {}
        -- 装备筛选条件
        local function func(info)
            -- 去掉穿戴、打孔以及不在配置表中的装备
            local equipId = info:call('getEquipId')
            local extraData = self.m_equipValidList[equipId]
            if extraData then
                local tinfo = ToolController:call("getToolInfoForLua", tonumber(extraData.goods_id))
                local rewardName = tinfo and tinfo:call("getName") or ""
                local strengthLevel = info:call("getStrengthLevel")
                if info:call("getBeOn") == false and info:call("getSite") ~= 6 and info:call("getHoles") == "" and (extraData.strengthen == 1 or strengthLevel <= 0) then
                    table.insert(tableData, {
                        color = info:call('getColor'),
                        level = info:call('getLevel'),
                        site = info:call('getSite'),
                        suitId = info:call("getSuitId"),
                        equipId = equipId,
                        equipUuid = info:call('getUuid'),
                        equipData = info,
                        extraData = extraData,
                        rewardName = rewardName,
                        rewardCount = self:calculateSmeltResult(info, extraData)
                    })
                end
            end
        end

        local handler = luaRegisterHandler(func)
        EquipmentController:call("dumpMyEquipsForLua", handler)

        --排序
        table.sort(tableData, function ( a, b )
            -- 颜色
            if a.color ~= b.color then
                return a.color > b.color
            end
    
            -- level
            if a.level ~= b.level then
                return a.level > b.level
            end
    
            -- 位置
            if a.site ~= b.site then
                return a.site > b.site
            end
    
            return a.equipId > b.equipId
        end)
        self.m_originEquipData = tableData
    elseif self.m_page == SmeltSelType.SMELT_MATERIAL then
        local mateTools = ToolController:call("getInstance"):getProperty("m_mateTools")
        local tableData = {}
        for index, value in ipairs(mateTools) do
            local tool = ToolController:call("getToolInfoByIdForLua", value)
            local extraData = self.m_materialValidList[value]
            if extraData then
                local tinfo = ToolController:call("getToolInfoForLua", tonumber(extraData.goods_id))
                local rewardName = tinfo and tinfo:call("getName") or ""
                if tool:call("getCNT") > 0 and extraData then
                    table.insert(tableData, {
                        materialID = value,
                        materialData = tool,
                        extraData = extraData,
                        rewardName = rewardName,
                        rewardCount = atoi(extraData.num),
                    })
                end
            end
        end

        table.sort(tableData, function(item1, item2)
            return atoi(item1.materialID) > atoi(item2.materialID)
        end)
        self.m_originMaterialData = tableData
    end
end

function EquipmentSmeltView:calculateSmeltResult(equipInfo, extraData)
    local realCount = 0
    if equipInfo and extraData then
        -- 随机属性数量
        local showDias = equipInfo:getProperty("showDias")
        local randomCount = #showDias - equipInfo:getProperty("extraCount")
        randomCount = randomCount < 0 and 0 or randomCount
        local randomRate = self.m_randomRateList[randomCount] or 0

        -- 强化加成
        local strengthLevel = equipInfo:call("getStrengthLevel")
        local strengthRate = self.m_strengthRateList[strengthLevel] or 0

        -- 向上取整
        realCount = math.ceil(extraData.num * (1 + randomRate + strengthRate))
    end
    
    return realCount
end

function EquipmentSmeltView:onLButtonClick(target)
    local tag = tonumber(target:getTag())
    self:onButtonClick(tag, true)
end

function EquipmentSmeltView:onRButtonClick(target)
    local tag = tonumber(target:getTag())
    self:onButtonClick(tag, false)
end

function EquipmentSmeltView:onButtonClick(tag, isLeft)
    local spr = isLeft and self.ui['m_lSelectSprite'..tag] or self.ui['m_rSelectSprite'..tag]
    local data = isLeft and self.m_filterTabs.suit or self.m_filterTabs.color
    data[tag] = not data[tag]
    spr:setVisible(data[tag])
    if not data[tag] then
        data[tag] = nil
    end
    
    -- 更新全选按钮
    local selectAll = true
    for i = 1, #equipColorStr do
        if not self.m_filterTabs.color[i] then
            selectAll = false
            break
        end
    end

    if selectAll then
        for i = 1, #equipSuitStr do
            if not self.m_filterTabs.suit[i] then
                selectAll = false
                break
            end
        end
    end

    self.ui.m_allSelectSprite:setVisible(selectAll)
end

function EquipmentSmeltView:onAllButtonClick()
    local visible = self.ui.m_allSelectSprite:isVisible()
    visible = not visible
    self.ui.m_allSelectSprite:setVisible(visible)

    local res = nil
    if visible then
        res = true
    end
    
    for i = 1, #equipSuitStr do
        self.ui['m_lSelectSprite'..i]:setVisible(visible)
        self.m_filterTabs.suit[i] = res
    end

    for i = 1, #equipColorStr do
        self.ui['m_rSelectSprite'..i]:setVisible(visible)
        self.m_filterTabs.color[i] = res
    end
end

function EquipmentSmeltView:onClickMateBtn()
    self.ui.m_equiBtn:setEnabled(true)
    self.ui.m_mateBtn:setEnabled(false)

    self.ui.m_selectNode:setVisible(false)
    self.m_page = SmeltSelType.SMELT_MATERIAL
    self.ui.m_onekeyBtn:setVisible(false)
    self.ui.m_smeltBtn:setVisible(false)
    self:resetFilter()
    self:refreshView()
end

function EquipmentSmeltView:onClickEquiBtn()
    self.ui.m_equiBtn:setEnabled(false)
    self.ui.m_mateBtn:setEnabled(true)

    self.ui.m_selectNode:setVisible(false)
    self.m_page = SmeltSelType.SMELT_EQUIP
    self.ui.m_onekeyBtn:setVisible(true)
    self.ui.m_smeltBtn:setVisible(true)
    self:resetFilter()
    self:refreshView()
end

function EquipmentSmeltView:onSelectBtnClick()
    self.ui.m_selectNode:setVisible(not self.ui.m_selectNode:isVisible())
    if self.m_page == SmeltSelType.SMELT_EQUIP then
        self.ui.m_suitRoot:setVisible(true)
        self.ui.m_colorRoot:setPositionX(234)
    else
        self.ui.m_suitRoot:setVisible(false)
        self.ui.m_colorRoot:setPositionX(150)
    end
end

function EquipmentSmeltView:onClickOnekeyBtn()
    -- 一键选择
    -- if not self.m_onekeySelectNode then
    --     self.m_onekeySelectNode = Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltFilterNode"):create(self)
    --     self:addChild(self.m_onekeySelectNode)
    -- end

    -- self.m_onekeySelectNode:setVisible(true)

    -- 功能调整 改为全选（保留当前已选择的装备）
    local msg = getLang("10200324", tostring(self.m_maxSelectCount)) -- 10200324=最大选取:{}，是否全选
    YesNoDialog:call("showYesNoFun", msg, cc.CallFunc:create(function() self:onOnekeySelectNew() end), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

-- 功能调整 改为全选（保留当前已选择的装备）
function EquipmentSmeltView:onOnekeySelectNew()
    local color = self.m_filterTabs.color
    local suit = self.m_filterTabs.suit
    for i, info in ipairs(self.m_tableData) do
        -- 一键选择数量上限
        if self:isSelectMaxCount() then
            break
        end

        -- 已选中的保留
        if not info.select then
            info.select = true
            self.m_selectData[info.equipUuid] = {
                rewardName = info.rewardName,
                rewardCount = info.rewardCount,
            }
        end
    end

    local curoff = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    self.m_tableView:setContentOffset(curoff)
end

function EquipmentSmeltView:onOnekeySelect(onekeyFilter)
    self.m_selectData = {}
    for i, info in ipairs(self.m_tableData) do
        local c = info.equipData:call('getColor')
        local s = info.equipData:call('getSite')
        if onekeyFilter.color[c+1] and (info.extraData.type ~= 1 or onekeyFilter.site[s+1]) then
            info.select = true
            self.m_selectData[info.equipUuid] = {
                rewardName = info.rewardName,
                rewardCount = info.rewardCount,
            }
        else
            info.select = false
        end

        -- 一键选择数量上限
        if self:isSelectMaxCount() then
            break
        end
    end

    local curoff = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    self.m_tableView:setContentOffset(curoff)
end

function EquipmentSmeltView:isSelectMaxCount()
    local count = 0
    for key, value in pairs(self.m_selectData) do
        if value then
            count = count + 1
        end
    end

    return self.m_maxSelectCount > 0 and count >= self.m_maxSelectCount
end

function EquipmentSmeltView:onClickPreview(equipInfo)
    if equipInfo then
        local equipData = equipInfo.equipData
        -- 熔炼之后的奖励数量
        self.ui.m_rewardLabel:setString("X"..equipInfo.rewardCount)

        self.ui.m_goodsIcon:removeAllChildren()
        CCCommonUtilsForLua:call("createGoodsIcon", tonumber(equipInfo.extraData.goods_id), self.ui.m_goodsIcon, CCSizeMake(50, 50))

        self.ui.m_previewNode:setVisible(true)
        local minfo = equipData
        local nameStr = _lang(minfo:call('getName'))
        local strengthLevel = 0
        if isFunOpenByKey("equipment_strengthen") then
            strengthLevel = equipData:call('getStrengthLevel')
            nameStr = nameStr..'+'..strengthLevel
        end
        
        self.ui.m_nameLabel:setString(nameStr)
        if (minfo:call('getSuitId') == 0 or not isFunOpenByKey("suit")) then
            self.ui.m_lvLabel:setString(_lang("102203").." "..minfo:call('getLevel'))
        else 
            self.ui.m_lvLabel:setString(_lang("102203").. " "..minfo:call('getLevel'))
        end
        
        --属性
        local isCanStrength = minfo:call('getCanStrength') and isFunOpenByKey("equipment_strengthen")
        local diags = minfo:getProperty('showDias')
        local height = 0
        self.ui.m_nodePros:removeAllChildren()

        local effectMap = {}
        for i, diag in ipairs(diags) do
            local strengthLevel = 0
            if(isCanStrength) then
                strengthLevel = minfo:call('getStrengthLevel') 
            end
            local tmpInfo = minfo:call('getBuffStr', i, strengthLevel)
            table.insert(effectMap, {name = getLang(diag), value = tmpInfo})
        end

        if CCCommonUtilsForLua:isFunOpenByKey("gem") then
            local eHole = {}
            local eGems = {}
            eHole = EquipmentGemController:getEquipHoles(minfo:call("getHoles"))
            eGems = EquipmentGemController:getEquipGems(minfo:call("getGems"))
        
            for i = 1, 3 do
                if eHole[i] and eGems[i] then
                    table.insert(effectMap, {name = getLang(eGems[i].effect_dialog), value = "+" .. EquipmentGemController:getGemEffectValue(eGems[i], true)})
                end
            end
        end

        for i, effect in ipairs(effectMap) do
            local item = Drequire('game.equipment.EquipmentDetailMove.EquipmentDMProsItem'):create()
            item:setParams({width = 350, scale = 0.8})
            self.ui.m_nodePros:addChild(item)
            item:setVisible(true)
            height = height-item:getBoundingBox().height
            item:setPosition(cc.p(50, height))
            item:refresh(effect)
        end
    end
end

function EquipmentSmeltView:onCanclePreview()
    self.ui.m_previewNode:setVisible(false)
end

function EquipmentSmeltView:onClickSmeltBtn()
    -- 熔炼
    local paramTable = {}
    local rewardArr = {} -- 增加碎片
    for key, value in pairs(self.m_selectData) do
        if value then
            local param = {
                itemid = key,
                num = 1,
            }
            table.insert(paramTable, param)
            if not rewardArr[value.rewardName] then
                rewardArr[value.rewardName] = 0
            end

            rewardArr[value.rewardName] = rewardArr[value.rewardName] + value.rewardCount * param.num
        end
    end

    if #paramTable > 0 then
        -- 提示
        local confirm = function ()
            local paramArr = CCArray:create()
            for index, value in ipairs(paramTable) do
                local dict = luaToDict4Cmd(value)
                if dict then
                    paramArr:addObject(dict)
                end
            end
            local cmd = Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltCommand").create(self.m_page, paramArr)
            cmd:send()
        end

        local rewardStr = ""
        for rewardName, rewardCount in pairs(rewardArr) do
            if rewardStr ~= "" then
                rewardStr = rewardStr .. ", "
            end
            rewardStr = string.join("", rewardStr, rewardName, "X", tostring(rewardCount))
        end

        -- 10200314=熔炼{0}X{1}，可获得{2}
        local msg = getLang("10200314", getLang("119027"), tostring(#paramTable), rewardStr)
        YesNoDialog:call("showYesNoFun", msg, cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("681272"))
    end
end

function EquipmentSmeltView:onClickMergeBtn()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("ComposeView"), "name")
    dict:setObject(CCString:create("36005789"), "itemId")
    LuaController:call("openPopViewInLua", dict)
end

function EquipmentSmeltView:registerTouchFuncs()
    local function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_spineLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_spineLayer:setTouchEnabled(true)
    self.ui.m_spineLayer:setSwallowsTouches(true)
end

function EquipmentSmeltView:onTouchBegan( x,y )
    if self.ui.m_spineLayer:isVisible() then
        return true
    end
end

function EquipmentSmeltView:onTouchMoved( x,y )
    
end

function EquipmentSmeltView:onTouchEnded( x,y )
    -- 点击之后取消动画
    if self.ui.m_spineLayer:isVisible() then
        self.ui.m_spineLayer:setVisible(false)
        self:onShowRewardAnim()
    end
end

function EquipmentSmeltView:showSmeltResult(paramsDict)
    self.m_rewardResultParams = dictToLuaTable(paramsDict)

    self.ui.m_spineLayer:setVisible(true)

    self:refreshData()

    local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
    local json = dpath .. "EquipmentSmelt_face.json"
    local atlas = dpath .. "sk_EquipmentSmelt_face.atlas"

    if cc.FileUtils:getInstance():isFileExist(json) == false
        or cc.FileUtils:getInstance():isFileExist(atlas) == false then
        json = "Spine/World/rm.json"
        atlas = "World/World_3.atlas"
    end
    
    if not self.m_resultSpine then
        self.m_resultSpine = IFSkeletonAnimation:call("create", json, atlas)
        self.m_resultSpine:setToSetupPose()
        self.m_resultSpine:setAnimation(0, "start", false)
        self.ui.m_spineNode:addChild(self.m_resultSpine)
        self.m_resultSpine:registerSpineEventHandler(
            function (event)
                self.ui.m_spineLayer:setVisible(false)
                self:onShowRewardAnim()
            end, spEventType.SP_ANIMATION_COMPLETE)
    else
        self.m_resultSpine:setToSetupPose()
        self.m_resultSpine:setAnimation(0, "start", false)
    end
end

function EquipmentSmeltView:onShowRewardAnim()
    if not self.m_rewardResultParams then
        return
    end

    -- 获得道具
    local rewardTbl = {}
    for index, resultData in ipairs(self.m_rewardResultParams.smeltResult) do
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(resultData.itemId))
        if tinfo then
            table.insert(rewardTbl, {
                type  = "7", -- C++ RewardType.R_GOODS
                value = {
                    count = tostring(tinfo:call("getCNT")),
                    itemId = resultData.itemId,
                    rewardAdd = tostring(resultData.num),
                }
            })
        end
    end
    
    self.m_rewardResultParams = nil

    local rwdArr = luaToArray(rewardTbl)
    PortActController:call("flyReward", rwdArr, false)
end

function EquipmentSmeltView:onClickShopBtn()
    if not isCrossServerNow() then -- 跨服不可以看到
        local obj = ActivityController:call("getActObj", "57567")
        if obj then
            local nowtime = tonumber(GlobalData:call("getWorldTime"))
            local sT = tonumber(obj:getProperty("startTime")) or 0
            local eT = tonumber(obj:getProperty("endTime")) or 0
            if nowtime >= sT and nowtime < eT then
                -- 商城
                local view = Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltShopView"):create()
                PopupViewController:addPopupInView(view)
                return
            end
        end
    end

    --活动未开启
    LuaController:flyHint("", "", getLang("168108"))
end

function EquipmentSmeltView:onClickHelpBtn()
    local params = {}
    params.title = getLang("165832") -- 165832=详情
    params.info = getLang("10200313") -- 10200313=熔炼规则说明：\n1.领主可以对装备材料进行熔炼获得\n1.开过孔的装备无法进行熔炼\n2.部分装备无法进行熔炼
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function EquipmentSmeltView:onSelectCell(selInfo)
    if selInfo.select then
        if self:isSelectMaxCount() then
            return
        end
        self.m_selectData[selInfo.equipUuid] = {
            rewardName = selInfo.rewardName,
            rewardCount = selInfo.rewardCount,
        }
    else
        self.m_selectData[selInfo.equipUuid] = nil
    end
end

function EquipmentSmeltView:gridAtIndex(tab, idx)
    idx = idx + 1
    if idx > #self.m_tableData then
        return nil
    end

    local data = self.m_tableData[idx]

    local grid = tab:dequeueGrid()
    if grid ~= nil then
        grid:setData(data, idx)
    else
        grid = Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltCell"):create(data, idx, self)
    end

    return grid
end

function EquipmentSmeltView:numberOfCellsInTableView(tab)
    return math.ceil(#self.m_tableData/4)
end

function EquipmentSmeltView:numberOfGridsInCell( tab )
    return 4
end

function EquipmentSmeltView:cellSizeForTable(tab, idx)
    return 155, 165
end

return EquipmentSmeltView