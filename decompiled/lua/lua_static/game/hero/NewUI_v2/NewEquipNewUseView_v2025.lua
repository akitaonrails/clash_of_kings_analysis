--[[
    NewEquipNewUseView_v2025
    英雄选装备
]]
local NewEquipNewUseView_v2025 = class('NewEquipNewUseView_v2025', PopupBaseView)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

local equipColorStr = {
    "119043",
    "119044",
    "119045",
    "119046",
    "119047",
    "119048"
}

local equipOnOffStr = {
    "9711892", -- 9711892=未穿戴
    "9711893", -- 9711893=已穿戴
}

local equipTypeNames = {
    "119014",
    "119015",
    "119016",
    "119017",
    "119018",
    "119019",
    "111664"
}

local SELECT_ALL = "all"
local suitIdGroupMap = {}

local kSUIT_FILTER_OTHER = 104905 -- 套装-其他
local EQUIP_PUTON_MSG = "equip.puton.msg"
local EQUIP_TAKEOFF_MSG = "equip.takeoff.msg"

function NewEquipNewUseView_v2025:create(param)
    local view = NewEquipNewUseView_v2025.new()

    CCLoadSprite:doResourceByCommonIndex(308,true)
    CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_EQUIP)

     Drequire("game.hero.NewUI_v2.NewEquipNewUseView_v2025_ui"):create(view, 1)
     if view:initView(param) then
         return view
     end
end

function NewEquipNewUseView_v2025:initView(param)
	self.m_heroId = param.heroId or ""
    self.m_weapType = param.site 
    self.m_fromView = param.fromView or 0
    self.control = EquipRetrofitController:getInstance()

    self.m_initAniFin = false

    self.m_currEquipType = self.m_weapType
    registerNodeEventHandler(self)
    self:refreshUILayout()

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
	self:registerScriptTouchHandler(onTouch)
    
    if isFunOpenByKey("EquipNewUseView_Filter") then 
    end 
    
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_takeOffBtn, getLang("119003")) 
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_retrofitBtn, getLang("52376251"))

    if self.m_weapType == 6 then
        if isFunOpenByKey("dragonglass_charge") then 
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_retrofitBtn, getLang("102271")) 
        else 
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_retrofitBtn, getLang("111692")) 
        end
    end
    
    self.ui.m_leftArrow:setVisible(self.m_weapType > 0 and self.m_weapType <= 6)
    self.ui.m_rightArrow:setVisible(self.m_weapType  < 6)

    if self.m_weapType == 6 and  (not self:isOpenLongJing()) then 
        self.ui.m_rightArrow:setVisible(false)
    end 
    
    -- self.ui.m_skillNode:setVisible(isFunOpenByKey("one_key_load_tag"))
    -- self.ui.m_colorNode:setVisible(self.ui.m_skillNode:isVisible())
     
    -- local heroList = HeroManager.getHeroInfo()
    -- local heroInfo = heroList[self.m_heroId]

    -- -- 额外传输的数据，用于模拟穿戴使用
    -- self.m_extendData = param.extendData
    -- self.equipPutOnFun = param.equipPutOnFun
    -- if self.m_extendData and self.m_heroId == SettingListPlayerId then
	-- -- 	-- 因领主无法从英雄数据获取，模拟等级数据
	--  	heroInfo = {}
	--     -- local t = GlobalData:call("shared")
	--     heroInfo.id = SettingListPlayerId
	-- 	heroInfo.level = tonumber(GlobalData:call("getPlayerInfo"):getProperty("level"))
    -- end

    --  self.level = heroInfo.level
    

    -- self:setTouchEnabled(true)
    -- self:registerScriptTouchHandler(onTouch)

    -- self.parentView = param.parentView
      self.equipType = tonumber(self.m_weapType)
    -- self.equipCall = param.equipCall
    -- self.filterFunc = param.filterFunc

    -- self.ui.m_leftArrow:setVisible(self.equipType > 0)
    -- self.ui.m_rightArrow:setVisible(self.equipType < 5)

    local equipUuid = EquipmentController:call("FindOnEquipBySite", self.equipType, tostring(self.m_heroId))
    local equipInfo = nil
    if equipUuid ~= "" then
        equipInfo = EquipmentController:call("getMyEquipInfoByUuid", tostring(equipUuid))
    end
    self.equipInfo = equipInfo
    self.m_openTabs = {} --展开的选项
    self.m_filterTabs = {color = {}, onOff = {}}
    self.m_originData = {}
    self.m_tableData = {}

    -- -- prosList
    local parent = self.ui.m_prosList
    local viewSize = parent:getContentSize();
	local scrollView = CCScrollView:create(viewSize)
    scrollView:setDirection(kCCScrollViewDirectionVertical)
    scrollView:setDelegate()
    parent:addChild(scrollView)
    self.ui.m_nodePros:removeFromParent()
    scrollView:addChild(self.ui.m_nodePros)
    self.m_svPros = scrollView

    self:initLabel()
    self:initSuitFilter()
    self:initData()
    self:createTableView()
    self:initFilterNode()

    self:initTop()
    self:filterData()
    self.m_tableView:reloadData()
    return true
end




function NewEquipNewUseView_v2025:refresh()

end 
function NewEquipNewUseView_v2025:isOpenLongJing()
    local  isOpenLongJing = false 
    if sw == "" or sw == "0" then
        isOpenLongJing = false
    elseif sw == "1" then
        isOpenLongJing = true
    else
        isOpenLongJing = CCCommonUtilsForLua:call("checkVersion", sw)
    end
    local mainCityLv = FunBuildController:call("getMainCityLv")

    if mainCityLv < 15 then 
        isOpenLongJing = false
    end 

    return isOpenLongJing
end 

--刷新布局
function NewEquipNewUseView_v2025:refreshUILayout()
    local extH = self:getExtendHeight()
    local m_infoList = self.ui.m_infoList
     
    --  m_infoList:setPositionY(m_infoList:getPositionY()-extH);
    --  m_infoList:setContentSize(CCSize(m_infoList:getContentSize().width, m_infoList:getContentSize().height+extH));
     
     self.m_tableViewSize = m_infoList:getContentSize()

end 
function NewEquipNewUseView_v2025:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if not touchInside(self.ui.m_infoList, x, y) then
        return true
    end

    return false
end

function NewEquipNewUseView_v2025:onTouchMoved(x, y)

end

function NewEquipNewUseView_v2025:onTouchEnded(x, y)
    local dx = x - self.m_startTouchPt.x
    local minDist = 50
    if dx > minDist then
        -- 向左滑动
        self:updateUI(-1)
    elseif dx < -minDist then
        -- 向右滑动
        self:updateUI(1)
    end
end

function NewEquipNewUseView_v2025:onLeftBtnClick()
    self:updateUI(-1)
end

function NewEquipNewUseView_v2025:onRightBtnClick()
    self:updateUI(1)
end

function NewEquipNewUseView_v2025:updateUI(direction)
    local tempType = self.m_currEquipType + direction
    if tempType < 0 or tempType > 5 then
        return
    end
    
    self.ui.m_leftArrow:setVisible(tempType > 0)
    self.ui.m_rightArrow:setVisible(tempType < 5)
    self.m_currEquipType = tempType
    self.equipType = tonumber(tempType)
    self.m_openTabs = {} --展开的选项
    self.m_tableData = {}

    local equipUuid = EquipmentController:call("FindOnEquipBySite", self.equipType, tostring(self.m_heroId))
    local equipInfo = nil
    if equipUuid ~= "" then
        equipInfo = EquipmentController:call("getMyEquipInfoByUuid", tostring(equipUuid))
    end
    self.equipInfo = equipInfo

    self:initLabel()
    self:initData()
    self:initTop()
    self:filterData()
    self.m_tableView:reloadData()
end

function NewEquipNewUseView_v2025:initLabel()
    local type = getLang(equipTypeNames[self.equipType+1])
    self.ui.m_titleTxt:setString(type)
    self.ui.m_noEquipLabel:setString(getLang("119042", type))
end

function NewEquipNewUseView_v2025:initSuitFilter()
    local filterCfg = CCCommonUtilsForLua:getGroupByKey("equipment_bag_suit_filter")
    self.m_suitFilterVec = {}
    for key, value in pairs(filterCfg) do
        table.insert(self.m_suitFilterVec, {
            selState  = false,                  -- 选中状态
            bitIndex  = atoi(value.id),         -- 编号从 1 开始，以字符串存储选中状态
            suitGroup = atoi(value.suit_group), -- 套装类型
            groupName = value.group_name,       -- 套装名
            tableView = self.ui.m_filterTableView,
            parentNode = self.ui.m_suitFilterNode,
            callback  = function(bitIndex) self:onSuitBtnClick(bitIndex) end,
        })
    end

    table.sort(self.m_suitFilterVec, function(left, right)
        if left.suitGroup == kSUIT_FILTER_OTHER then
            return false
        elseif right.suitGroup == kSUIT_FILTER_OTHER then
            return true
        end
        return left.bitIndex < right.bitIndex
    end)
    
    for index, value in ipairs(self.m_suitFilterVec) do
        value.bitIndex = index
    end

    local filteredSuit = cc.UserDefault:getInstance():getStringForKey("NewEquipNewUseView_v2025_FilterSuit",  SELECT_ALL)
    if filteredSuit ~= SELECT_ALL then
        local suitVec = string.split(filteredSuit, "|")
        for i, v in ipairs(suitVec) do
            self.m_suitFilterVec[i].selState = atoi(v) > 0
        end
    else
        for i, v in ipairs(self.m_suitFilterVec) do
            v.selState = true
        end
    end

    self.ui:setTableViewDataSource("m_filterTableView", self.m_suitFilterVec)
end

function NewEquipNewUseView_v2025:initData()
    self.m_tableData = {}
   
    local curUuid = EquipmentController:call("FindOnEquipBySite", self.equipType, self.m_heroId);
    -- 装备筛选条件
    local function func( info )

        local  isgetUniversal =  info:call("getUniversal") ~= 1 
        local  isHeroEquip =  info:call("isHeroEquip")
        local   isUid =  info:call("getUuid") ~= curUuid
        
         local   site =  info:call("getSite")
        if  self.m_currEquipType == info:call("getSite") and isUid  then

            if self.m_heroId == "" and isHeroEquip then 
            else 
                table.insert(self.m_tableData, info)
            end 
           
        end
    end

    local handler = luaRegisterHandler(func)
    EquipmentController:call("dumpMyEquipsForLua", handler)
     
    local  equipCall = function( mUuid )
        
        local tinfo = EquipmentController:call("getMyEquipInfoByUuid", mUuid)

        if not tinfo then
            return  
        end 
        
        local curUUid = EquipmentController:call("FindOnEquipBySite",tinfo:call("getSite"))
        EquipmentController:call("startPutOnEquipment",mUuid,curUUid)

    end 
    for index, value in ipairs(self.m_tableData) do
        value.m_color = value:call('getColor')
        value.m_level = value:call('getLevel')
        value.m_onOff = value:call('getBeOn')
        value.m_equipId = value:call('getEquipId')
        value.m_equipUuid = value:call("getUuid")
        value.m_suitId = value:call("getSuitId")
        value.m_power = EquipmentController:call("getInstance"):call("getEquipPowerByUuid", value.m_equipUuid)
        if not suitIdGroupMap[value.m_suitId] then
            suitIdGroupMap[value.m_suitId] = atoi(CCCommonUtilsForLua:getPropByIdGroup("suit", tostring(value.m_suitId), "suit_group"))
        end
        value.m_suitGroup   = suitIdGroupMap[value.m_suitId]

        -- 回调相关
        value.m_tagetHeroId = self.m_heroId
        value.m_extendData  = self.m_extendData
        value.equipPutOnFun = self.equipPutOnFun
        value.equipType     = self.equipType
        value.equipCall     = equipCall
    end

    --排序
    table.sort(self.m_tableData, function ( a, b )
        if a.m_onOff ~= b.m_onOff then
            return not a.m_onOff
        end

        -- -- 能否穿戴
        -- if a.m_level > self.level and b.m_level <= self.level then
        --     return false
        -- end
        -- if a.m_level <= self.level and b.m_level >self.level then
        --     return true
        -- end

        -- 战斗力
        if a.m_power ~= b.m_power then
            return a.m_power > b.m_power
        end

        -- 颜色
        if a.m_color ~= b.m_color then
            return a.m_color > b.m_color
        end

        -- level
        if a.m_level ~= b.m_level then
            return a.m_level > b.m_level
        end

        -- -- -- 位置
        -- if a.m_site ~= b.m_site then
        --     return a.m_site > b.m_site
        -- end

        return a.m_equipId > b.m_equipId
    end)
    self.m_originData = self.m_tableData
end

function NewEquipNewUseView_v2025:filterData()
    -- 筛选数据
    local color = self.m_filterTabs.color
    local onOff = self.m_filterTabs.onOff

    local showOtherSuit = false
    local selectSuitMap = {}
    for index, value in ipairs(self.m_suitFilterVec) do
        if value.selState == true then
            if value.suitGroup == kSUIT_FILTER_OTHER then
                showOtherSuit = true
            else
                selectSuitMap[value.suitGroup] = true
            end
        else 
            selectSuitMap[value.suitGroup] = false  --保证所有套装 必有值
        end
    end

    self.m_tableData = {}
    for i, info in ipairs(self.m_originData) do
        local c = info.m_color
        local s = info.m_onOff
        if color[c+1] and ((s and onOff[2]) or (not s and onOff[1])) then
            if showOtherSuit then
                -- 如果包含“其他”，则筛选条件为 不在筛选列表中 或者 在其中并且被选中
                if selectSuitMap[info.m_suitGroup] == nil or selectSuitMap[info.m_suitGroup] == true then
                    table.insert(self.m_tableData, info)
                end
            else
                -- 如果不包含“其他”，则筛选条件为 在筛选列表中并且被选中
                if selectSuitMap[info.m_suitGroup] == true then
                    table.insert(self.m_tableData, info)
                end
            end
        end
    end
   
    if self.equipType == 6 then
		table.insert(self.m_tableData,{cellType  = "moreLongjing",equipType = self.equipType})
	else
	    table.insert(self.m_tableData,{cellType = "moreEquip",equipType = self.equipType})
		table.insert(self.m_tableData,{cellType = "moreSuit",equipType = self.equipType})
	end
end

function NewEquipNewUseView_v2025:initTop()
    local isDetail = self.equipInfo ~= nil
    self.ui.m_msgNode:setVisible(not isDetail)
    self.ui.m_equipNode:setVisible(isDetail)

    if isDetail then
        self.ui.m_msgNode:setVisible(false)
        self.ui.m_equipNode:setVisible(true)
        local minfo = self.equipInfo
        local euuid = minfo:call('getUuid')
        self.ui.m_picNode:removeAllChildren()
        local dict = CCDictionary:create()
        dict:setObject(self.ui.m_picNode, "node");
        local dict2 = CCDictionary:create()
        dict2:setObject(CCString:create(euuid), "eUuid")
        dict2:setObject(CCString:create("100"), "size")
        dict2:setObject(CCString:create("1"), "noStrengthLv");
        dict:setObject(dict2, "data")
        local suitStone = CCDictionary:create()
        dict2:setObject(suitStone, "suitStone")
        suitStone:setObject(CCInteger:create(80), "x")
        suitStone:setObject(CCInteger:create(25), "y")
        suitStone:setObject(CCString:create("top"), "layout")
        suitStone:setObject(CCInteger:create(1), "dir")
        Drequire("game.equipment.EquipmentIcon"):create(dict)
        local nameStr = _lang(minfo:call('getName'))
        if(minfo:call('getStrengthLevel')>0 and isFunOpenByKey("equipment_strengthen"))then
            nameStr = nameStr..'+'..minfo:call('getStrengthLevel')
        end
        self.ui.m_nameLabel:setString(nameStr)
        if (minfo:call('getSuitId') == 0 or not isFunOpenByKey("suit")) then
        
            self.ui.m_lvLabel:setString(_lang("102203").." "..minfo:call('getLevel'))
            self.ui.m_suitBtn:setVisible(false)
        else
            self.ui.m_lvLabel:setString(_lang("102203").. " "..minfo:call('getLevel'))
            self.ui.m_suitBtn:setVisible(true)
        end

        --属性设置
        local isCanStrength = minfo:call('getCanStrength') and isFunOpenByKey("equipment_strengthen")
        local diags = minfo:getProperty('showDias')
	    local extraCount = minfo:getProperty("extraCount")
        local height = 0
        
        local effectMap = {}
        for i, diag in ipairs(diags) do
            local strengthLevel = 0
            if(isCanStrength) then
                strengthLevel = minfo:call('getStrengthLevel') 
            end
            local tmpInfo = minfo:call('getBuffStr', i, strengthLevel);
            local data = {name = getLang(diag), value = tmpInfo}
            if i > extraCount and extraCount > 0 then
                data.color = cc.c3b(66, 156, 224)
			end
            table.insert(effectMap, data)
        end

        if CCCommonUtilsForLua:isFunOpenByKey("gem") then
            local eHole = {}
            local eGems = {}
            eHole = EquipmentGemController:getEquipHoles(minfo:call("getHoles"))
            eGems = EquipmentGemController:getEquipGems(minfo:call("getGems"))
        
            for i = 1, 3 do
                if eHole[i] and eGems[i] then
                    local effectStr, _ = EquipmentGemController:getGemEffectValue(eGems[i], true)
                    table.insert(effectMap, {name = getLang(eGems[i].effect_dialog), value = effectStr, gemIcon = eGems[i].icon})
                end
            end

            --【Awen】装备宝石
            self.ui.m_gemBtn:setVisible(minfo:call("getSite") ~= 6)
            -- 屏蔽宝石按钮
            self.ui.m_gemBtn:setVisible(false)
        else
            self.ui.m_gemBtn:setVisible(false)
        end

        -- retrofit
        local retrofitCtr = EquipRetrofitController:getInstance()
        local open = retrofitCtr:isOpenRetrofit()
        open = open and minfo:call('getRetrofit')
        if open then
            local retrofitModel = retrofitCtr:getRetrofitModel()
            local attributes = retrofitModel:getRetrofitAttributes(minfo:call('getRetrofitAttrStr'), minfo:call('getEquipId'))

            local tmp  =  {}
            if CCCommonUtilsForLua:isFunOpenByKey("equip_attribute_new") then 
                for i,v in ipairs(attributes) do
                    if not tmp[v.id] then 
                        tmp[v.id] = {}
                    end 
                    table.insert(tmp[v.id], v)
                   
                end
                
                for index, value in pairs(tmp) do
                    local i =  0 
                   for value ,v in ipairs(value) do
    
                    if v.effectId ~= '0' then
                        i = i + 1 
                        local name = nil  
                        if i == 1 then 
                             local str = 'Lv'..v.lv
                            
                             if v.lv >= 10 and v.lv < 100 then
                                str = str .."  "
                             elseif v.lv >= 100 then
                                str = str .."  "
                             else 
                                 str = str .." "
                             end
                             name = table.concat({str, getLang(v.effectCfg.desc)}, ' ')
                        else 
                             local str = "        "
                             if v.lv >= 10 and v.lv < 100 then
                                str = str .."   "
                             elseif v.lv >= 100 then
                                str = str .."     "
                             end
                             name = table.concat({str,getLang(v.effectCfg.desc)}, '')
                        end 
                      
                        local value = DataController.LuaEffectController:getEffectFormatStr(v.effectCfg.effect, v.value)
                        local data = {name = name, value = value, }
                        table.insert(effectMap, data)
                    end
                   end 
                    -- body
                end
            else
                for i,v in ipairs(attributes) do
                    if v.effectId ~= '0' then
                        local    name = table.concat({'Lv', v.lv, getLang(v.effectCfg.desc)}, '')
                        local value = DataController.LuaEffectController:getEffectFormatStr(v.effectCfg.effect, v.value)
                        local data = {name = name, value = value, }
                        table.insert(effectMap, data)
                    end
                end
            end 
   
           
             
        end

        self.ui.m_nodePros:removeAllChildren()
        for i, effect in ipairs(effectMap) do
            local item = Drequire('game.equipment.EquipmentDetailMove.EquipmentDMProsItem'):create()
            item:setParams({width = 350, scale = 0.9})
            self.ui.m_nodePros:addChild(item)
            item:setVisible(true)
            height = height-item:getBoundingBox().height
            item:setPositionY(height)
            item:refresh(effect)
        end
        local viewSize = self.m_svPros:getViewSize()
        local contentSize = cc.size(viewSize.width, -height)
        self.m_svPros:setContentSize(contentSize)
        self.ui.m_nodePros:setPosition(cc.p(80, -height))
        self.m_svPros:setContentOffset(cc.p(0, viewSize.height-contentSize.height))

        local isCanStrength = minfo:call("getCanStrength") and CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen")
        -- 屏蔽强化按钮
        isCanStrength = false
        self.ui.m_equipStrengthBtn:setVisible(isCanStrength)

        self.ui.m_equipSprNode:removeAllChildren()
        if isCanStrength then
            local pic = "icon_equip_strength.png"
            local sf = CCLoadSprite:call("getSF", pic)
            if sf == nil then
                pic = "IronIngot_Hammer.png"
            end
            local spr = CCLoadSprite:call("createSprite", pic)
            self.ui.m_equipSprNode:addChild(spr)
            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
        end

        local dg_id = minfo:call('getEquipId')
        local site = minfo:call('getSite') -- 0~5：装备  6：龙晶
        local power = 0
        if site == 6 then
            power = EquipmentController:getLongJingPower(dg_id, euuid)
        else
            power = EquipmentController:getTotalEquipmentPower(self.equipInfo)
        end
        
        if power == 0 then
            power = EquipmentController:call("getInstance"):call("getEquipPowerByUuid", euuid)
        end
        --local power2 = EquipmentController:call("getInstance"):call("getEquipPowerByUuid", euuid)
        self.ui.m_powerLabel:setString(CC_CMDITOA(power))
        self.ui.m_powerNode:setPositionX(0 - (40+self.ui.m_powerLabel:getContentSize().width)/2)
    else
        self.ui.m_msgNode:setVisible(true)
        self.ui.m_equipNode:setVisible(false)
    end
end

function NewEquipNewUseView_v2025:initFilterColorAndOnOff()
    -- 初始化缓存的颜色和穿戴条件
    local filteredColor = cc.UserDefault:getInstance():getStringForKey("NewEquipNewUseView_v2025_FilterColor", SELECT_ALL)
    local filteredOnOff = cc.UserDefault:getInstance():getStringForKey("NewEquipNewUseView_v2025_FilterOnOff", SELECT_ALL)

    if filteredColor == SELECT_ALL then
        for i = 1, #equipColorStr do
            self.m_filterTabs.color[i] = true
        end
    else
        local colorVec = string.split(filteredColor, "|")
        for i, v in ipairs(colorVec) do
            self.m_filterTabs.color[atoi(i)] = atoi(v) > 0
        end
    end

    if filteredOnOff == SELECT_ALL then
        for i = 1, #equipOnOffStr do
            self.m_filterTabs.onOff[i] = true
        end
    else
        local onOffVec = string.split(filteredOnOff, "|")   -- 未穿戴|已穿戴
        for i, v in ipairs(onOffVec) do
            self.m_filterTabs.onOff[atoi(i)] = atoi(v) > 0
        end
    end
end

function NewEquipNewUseView_v2025:initFilterNode()
    -- 初始化筛选
    self:initFilterColorAndOnOff()
    
    self.ui.m_lTitleLabel:setString(_lang("221054"));
    self.ui.m_rTitleLabel:setString(_lang("221055"));
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnFilter, _lang("101274"));

    -- 初始化选项ui
    local isAllSelected = true
    for i = 1, #equipColorStr do
        local select = self.m_filterTabs.color[i]
        isAllSelected = isAllSelected and select
        self.ui['m_lLabel'..i]:setString(getLang(equipColorStr[i]))
        self.ui['m_lSelectSprite'..i]:setVisible(select)
    end
    self.ui.m_allColorSprite:setVisible(isAllSelected)

    isAllSelected = true
    for i = 1, #equipOnOffStr do
        local select = self.m_filterTabs.onOff[i]
        isAllSelected = isAllSelected and select
        self.ui['m_rLabel'..i]:setString(getLang(equipOnOffStr[i]))
        self.ui['m_rSelectSprite'..i]:setVisible(select)
    end
    self.ui.m_allOnOffSprite:setVisible(isAllSelected)

    isAllSelected = true
    for index, value in ipairs(self.m_suitFilterVec) do
        if not value.selState then
            isAllSelected = false
            break
        end
    end
    self.ui.m_allSuitSprite:setVisible(isAllSelected)

    self.ui.m_selectNode:setVisible(false)
    self.ui.m_suitFilterNode:setVisible(false)
end

function NewEquipNewUseView_v2025:createTableView()
    local tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTableMain(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndexMain(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableViewMain(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_infoList:addChild(tableView)
    self.m_tableView = tableView
end

function NewEquipNewUseView_v2025:cellSizeForTableMain(tab, idx)
    
    local equipInfo = self.m_tableData[idx+1]
    if equipInfo.cellType == "moreEquip" or equipInfo.cellType == "moreSuit" or equipInfo.cellType == "moreLongjing" then
		return 640,240
    else 
        local uuid = equipInfo:call('getUuid')

        if self.m_openTabs[uuid] then
            return 620, 460
        else
            return 620, 230
        end
    end 
    
end

function NewEquipNewUseView_v2025:tableCellAtIndexMain(tab, idx)
    local cell = tab:dequeueCell()
    local tabIdx = idx+1
    if not cell then
        cell = Drequire("game.hero.NewUI_v2.NewHeroEquipmentCell_v2025"):create(self.callback)
    end
    cell:refreshCell(self.m_tableData[tabIdx], idx, self.m_openTabs,self.m_fromView,self.heroId)
    -- 第一个 cell 的穿戴按钮注册到引导系统
    if idx == 0 and cell.m_putOnBtn then
        LuaScriptGuideController:getInstance():addUI("wear_lord_first_equipment_Btn", cell.m_putOnBtn)
    end
    return cell
end

function NewEquipNewUseView_v2025:numberOfCellsInTableViewMain(tab)
    return #self.m_tableData
end

function NewEquipNewUseView_v2025:onClickSuitBtn()
    EquipmentController:openSuitDetail(self.equipInfo:call('getSuitId'),self.equipInfo:call('getHeroId'))
end

function NewEquipNewUseView_v2025:onSelectBtnClick()
    self.ui.m_selectNode:setVisible(not self.ui.m_selectNode:isVisible())
    self.ui.m_suitFilterNode:setVisible(not self.ui.m_suitFilterNode:isVisible())
end

function NewEquipNewUseView_v2025:onLButtonClick( target )
    local tag = tonumber(target:getTag())
    self:onButtonClick(tag, true)

    local allSelect = true
    local data = self.m_filterTabs.color
    for i = 1, #equipColorStr do
        if not data[i] then
            allSelect = false
            break
        end
    end
    self.ui.m_allColorSprite:setVisible(allSelect)
end

function NewEquipNewUseView_v2025:onRButtonClick( target )
    local tag = tonumber(target:getTag())
    self:onButtonClick(tag, false)

    local allSelect = true
    local data = self.m_filterTabs.onOff
    for i = 1, #equipOnOffStr do
        if not data[i] then
            allSelect = false
            break
        end
    end
    self.ui.m_allOnOffSprite:setVisible(allSelect)
end

function NewEquipNewUseView_v2025:onButtonClick(tag, isLeft)
    local spr = isLeft and self.ui['m_lSelectSprite'..tag] or self.ui['m_rSelectSprite'..tag]
    local data = isLeft and self.m_filterTabs.color or self.m_filterTabs.onOff
    data[tag] = not data[tag]
    spr:setVisible(data[tag])
    if not data[tag] then
        data[tag] = nil
    end
end

function NewEquipNewUseView_v2025:onAllColorClick()
    local visible = self.ui.m_allColorSprite:isVisible()
    visible = not visible
    self.ui.m_allColorSprite:setVisible(visible)

    local res = nil
    if visible then
        res = true
    end
    for i = 1, #equipColorStr do
        self.ui['m_lSelectSprite'..i]:setVisible(visible)
        self.m_filterTabs.color[i] = res
    end
end

function NewEquipNewUseView_v2025:onAllOnOffClick()
    local visible = self.ui.m_allOnOffSprite:isVisible()
    visible = not visible
    self.ui.m_allOnOffSprite:setVisible(visible)

    local res = nil
    if visible then
        res = true
    end

    for i = 1, #equipOnOffStr do
        self.ui['m_rSelectSprite'..i]:setVisible(visible)
        self.m_filterTabs.onOff[i] = res
    end
end

function NewEquipNewUseView_v2025:onAllSuitBtnClick()
    -- 取消全选 按 全不选 处理
    self.ui.m_allSuitSprite:setVisible(not self.ui.m_allSuitSprite:isVisible())
    
    for index, value in ipairs(self.m_suitFilterVec) do
        value.selState = self.ui.m_allSuitSprite:isVisible()
    end

    self.ui:setTableViewDataSource("m_filterTableView", self.m_suitFilterVec)
end

function NewEquipNewUseView_v2025:onSuitBtnClick(index)
    if 0 <= index and index < #self.m_suitFilterVec then
        -- local selItem = self.m_suitFilterVec[index+1]
        -- selItem.selState = not selItem.selState
        
        -- 更新 全选按钮 的状态
        local isAllSelected = true
        for index, value in ipairs(self.m_suitFilterVec) do
            if not value.selState then
                isAllSelected = false
                break
            end
        end
        self.ui.m_allSuitSprite:setVisible(isAllSelected)
    end
end

function NewEquipNewUseView_v2025:onConfirmBtnClick()
    --筛选
    self.ui.m_selectNode:setVisible(false)
    self.ui.m_suitFilterNode:setVisible(false)
    self:filterData()
    self:saveFilterData()
    self.m_tableView:reloadData()
end

function NewEquipNewUseView_v2025:saveFilterData()
    local filteredColor = ""
    if self.ui.m_allColorSprite:isVisible() then
        filteredColor = SELECT_ALL
    else
        local data = self.m_filterTabs.color
        for index = 1, #equipColorStr do
            if index == 1 then
                filteredColor = data[index] and "1" or "0"
            else
                filteredColor = string.format("%s|%s", filteredColor, data[index] and "1" or "0")
            end
        end
    end
    cc.UserDefault:getInstance():setStringForKey("NewEquipNewUseView_v2025_FilterColor", filteredColor)

    local filteredOnOff = ""
    if self.ui.m_allOnOffSprite:isVisible() then
        filteredOnOff = SELECT_ALL
    else
        local data = self.m_filterTabs.onOff
        for index = 1, #equipOnOffStr do
            if index == 1 then
                filteredOnOff = data[index] and "1" or "0"
            else
                filteredOnOff = string.format("%s|%s", filteredOnOff, data[index] and "1" or "0")
            end
        end
    end
    cc.UserDefault:getInstance():setStringForKey("NewEquipNewUseView_v2025_FilterOnOff", filteredOnOff)

    local filteredSuit = ""
    if self.ui.m_allSuitSprite:isVisible() then
        filteredSuit = SELECT_ALL
    else
        for index, value in ipairs(self.m_suitFilterVec) do
            if index == 1 then
                filteredSuit = value.selState and "1" or "0"
            else
                filteredSuit = string.format("%s|%s", filteredSuit, value.selState and "1" or "0")
            end
        end
    end
    cc.UserDefault:getInstance():setStringForKey("NewEquipNewUseView_v2025_FilterSuit",  filteredSuit)
end

function NewEquipNewUseView_v2025:onSelectCell()
    local Utils = Drequire('game.formationTrain.utils.Utils')
    Utils.reloadData(self.m_tableView)
end

function NewEquipNewUseView_v2025:onClickGem()
    if self.equipInfo then
        if self.m_weapType == 6 then
            local view = Drequire("game.longjing.LongjingInfoView"):create(self.equipInfo:call("getUuid"))
	        PopupViewController:addPopupView(view)
            return
        end
        if CCCommonUtilsForLua:isFunOpenByKey("gem") then
            require("game.equipment.gem.EquipmentGemController").getInstance():openEquipInfoView({ eUuid = self.equipInfo:call("getUuid") })
        end
    end
end

function NewEquipNewUseView_v2025:onClickEquipStrength()
    if self.equipInfo then
        local view = Drequire("game.equipment.EquipmentUpgrade.EquipmentStrengthView"):create(self.equipInfo:call("getUuid"))
        PopupViewController:addPopupView(view)
    end
end

function NewEquipNewUseView_v2025:onTakeOffClick()
    if self.equipInfo then
        local uuid = self.equipInfo:call("getUuid")
        EquipmentController:call("startTakeOffEquipment", uuid, self.m_heroId)
        CCSafeNotificationCenter:postNotification("change.mate.sel", CCString:create(uuid))
    end
end

function NewEquipNewUseView_v2025:refreshView()
    local curUuid = EquipmentController:call("FindOnEquipBySite", self.equipType, self.m_heroId);
    if curUuid == "" then
        self.equipInfo = nil
    else
        self.equipInfo = EquipmentController:call("getMyEquipInfoByUuid", curUuid)
    end
    


    self:initData()
    self:initTop()
    self:filterData()
    
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_NIGHT_ARENA or serverType == ServerType.SERVER_NIGHT_ARENA_TEST then
        self.ui.m_boxBtn:setVisible(false)
        self.ui.m_shuijingBtn:setVisible(false)
    else 
        self.ui.m_boxBtn:setVisible( not (self.m_weapType == 6))
        self.ui.m_shuijingBtn:setVisible(self.m_weapType == 6)
     
    end 

    self.m_tableView:reloadData()
end

function NewEquipNewUseView_v2025:showPowerEffect( data )
    -- local power = tolua.cast(data,"CCDouble"):getValue()
    -- if power < 0 then
    --     UIComponent:call("getInstance"):call("showFlyCBViewPower", power)
    -- end
end

function NewEquipNewUseView_v2025:onBoxBtnClick()
    local dict1 = CCDictionary:create()
	dict1:setObject(CCString:create("EquipmentBagView"), "name")
	dict1:setObject(CCBool:create(false), "isFromWorkshop")
    dict1:setObject(CCInteger:create(1), "defaultTab")
    
	LuaController:call("openPopViewInLua", dict1)

end 

function NewEquipNewUseView_v2025:onShuijingBtnClick()
    local colorPage = 1
    local uuid = EquipmentController:call("FindOnEquipBySite", 6)
    local tinfo = EquipmentController:call("getMyEquipInfoByUuid", uuid)
    if tinfo then
        colorPage = tinfo:call("getColor")
    end

    local EquipLongjingView = Drequire("game.longjing.EquipLongjingView")
    local view = EquipLongjingView:create(colorPage)
	PopupViewController:addPopupInView(view, true, false)
end

function NewEquipNewUseView_v2025:onEnter()

     registerScriptObserver(self, self.onSelectCell, "NewEquipNewUseView_v2025:onSelectCell")
     registerScriptObserver(self, self.refreshView, EQUIP_PUTON_MSG)
     registerScriptObserver(self, self.refreshView, EQUIP_TAKEOFF_MSG)
     registerScriptObserver(self, self.refreshView, "LONGJING_CLOSE_INFO_VIEW")
     registerScriptObserver(self, self.showPowerEffect, "equip.power.effect.show")
     self:refreshView()

end

function NewEquipNewUseView_v2025:onExit()
     unregisterScriptObserver(self, "NewEquipNewUseView_v2025:onSelectCell")
     unregisterScriptObserver(self, EQUIP_PUTON_MSG)
     unregisterScriptObserver(self, EQUIP_TAKEOFF_MSG)
     unregisterScriptObserver(self, "LONGJING_CLOSE_INFO_VIEW")
     unregisterScriptObserver(self, "equip.power.effect.show")
     LuaScriptGuideController:getInstance():rmUI("wear_lord_first_equipment_Btn")
end

return NewEquipNewUseView_v2025