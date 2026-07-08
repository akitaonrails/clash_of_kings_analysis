local HeroManager = require("game.hero.HeroManager")
HeroGarrisonEnterView = class("HeroGarrisonEnterView", function() return PopupBaseView:call("create") end)
HeroGarrisonEnterView.__index = HeroGarrisonEnterView

---------------------------信息 Start ---------------------------
HeroOfficeAppointCmd = class("HeroOfficeAppointCmd", LuaCommandBase)
function HeroOfficeAppointCmd.create(heroId , officeId , positionName )
    local ret = HeroOfficeAppointCmd.new()
    ret:initWithName("heroOffice.appoint")
    ret:putParam("heroId", CCString:create(tostring(heroId)))
    ret:putParam("officeId", CCString:create(tostring(officeId)))
    ret:putParam("positionName", CCString:create(tostring(positionName)))
    return ret
end

function HeroOfficeAppointCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end
    local cjyparams = dictToLuaTable(params)
    CCSafeNotificationCenter:postNotification("HeroOffice_EnterView_Refresh",params)
    --刷新编队界面驻守英雄
    CCSafeNotificationCenter:postNotification("msg.NewTroopsHeroSelect.refresh")
    return true
end
--------------------------- 信息 End ---------------------------

---------------------------信息 Start ---------------------------
HeroOfficeRemoveCmd = class("HeroOfficeRemoveCmd", LuaCommandBase)
function HeroOfficeRemoveCmd.create(heroId)
    local ret = HeroOfficeRemoveCmd.new()
    ret:initWithName("heroOffice.remove")
    ret:putParam("heroId", CCString:create(tostring(heroId)))
    return ret
end

function HeroOfficeRemoveCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end
    local cjyparams = dictToLuaTable(params)
    CCSafeNotificationCenter:postNotification("HeroOffice_EnterView_Refresh",params)
    --刷新编队界面驻守英雄
    CCSafeNotificationCenter:postNotification("msg.NewTroopsHeroSelect.refresh")
    return true
end
--------------------------- 信息 End ---------------------------

--------------------------- 局部函数声明 ------------------------

--------------------------- View Start ------------------------

local MAX_SUGGEST_ORDER = 100000000

function HeroGarrisonEnterView:create(info )
    -- MyPrint('HeroGarrisonEnterView:create')
    local ret = HeroGarrisonEnterView.new()
    Drequire("game.hero.NewHeroGarrison.HeroGarrisonEnterView_ui"):create(ret, 1)
    if ret:initView(info) == false then
        return nil
    end
    return ret
end

function HeroGarrisonEnterView:initView(info)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    -- self:setSwallowsTouches(true)

    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.ui.m_bellowNode:setPositionY(self.ui.m_bellowNode:getPositionY() + Cocos_iPhoneXBottomSpace)
    end

    -- 装备推荐
    self.m_officeRecommendOpen = CCCommonUtilsForLua:isFunOpenByKey("office_recommend_equip")
    if not self.m_officeRecommendOpen then
        self.ui.m_middleNode:setPositionY(self.ui.m_middleNode:getPositionY() - 60)
        self.ui.m_propTitleRoot:setPositionY(self.ui.m_propTitleRoot:getPositionY() + 60)
        self.ui.m_layerColor:setPositionY(self.ui.m_layerColor:getPositionY() + 60)
        local viewSize = self.ui.m_buffListTableView:getViewSize()
        self.ui.m_buffListTableView:setViewSize(cc.size(viewSize.width, viewSize.height + 60))
    end

    -- 排序优化，只计算一次
    self:initHeroOfficeTitle()
    
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_heroButton, getLang("108633")) 
    self.m_data = info
    if  CCCommonUtilsForLua:isFunOpenByKey("general_official_hero_level") then
        self.appoint_hero_level = tonumber(self.m_data.appoint_hero_level or "0")
    else
        self.appoint_hero_level = 0
    end
    self.ui.m_titleTxt:setString(getLang("169903"))
    if self.m_data.name then
        self.ui.m_desLabel:setString(getLang(self.m_data.name))
    end

    if self.appoint_hero_level > 0 then
        self.ui.m_heroLevelLabel:setString(getLang("683692", tostring(self.appoint_hero_level)))
        self.ui.m_heroLevelLabel:setVisible(true)
    else
        self.ui.m_heroLevelLabel:setVisible(false)
    end

    self.m_id = ""
    if self.m_data.id then
        self.m_id = self.m_data.id
    end
    
    self.m_changedHeroId = ""
    self.m_changedId = 1

    local heroInfoTbl = self:getHeroInfoList()
    if heroInfoTbl and heroInfoTbl[1] and heroInfoTbl[1].id then
        self.m_changedHeroId = heroInfoTbl[1].id
    end
    
    self.m_selecedId = 1
    self.m_selecedHeroId = ""
    if self.m_data.isSelected then
        self.m_selecedId = tonumber(self.m_data.isSelected)
    end

    -- 装备推荐
    self.ui.m_tabRoot:setVisible(self.m_officeRecommendOpen)
    if self.m_officeRecommendOpen then
        self:initSuitEquipArr()
        self:initRecommendTableView()
        self:onClickHeroRecommend()
    end

    self:refreshView()
    return true;
end

function HeroGarrisonEnterView:initHeroOfficeTitle()
    local officeInfo = HeroManager:getHeroOfficeInfo()
    self.m_heroOfficeInfo = {}
    if officeInfo then
        for k,v in pairs(officeInfo) do
            for i=1,#v.heroOrderList do
                if v.heroOrderList[i] then
                    self.m_heroOfficeInfo[v.heroOrderList[i]] = CCCommonUtilsForLua:call("getPropById", tostring(v.id), "name")
                end
            end
        end
    end
end

function HeroGarrisonEnterView:getheroOfficeTitleByHeroId(heroId)
    -- 排序优化
    if heroId and self.m_heroOfficeInfo then
        return self.m_heroOfficeInfo[heroId] or ""
    end

    return ""
end

function HeroGarrisonEnterView:refreshHeroListTableView(  )
    -- if self.m_selecedId == 1 then
    --     self.m_selecedHeroId = self.m_data.master
    -- elseif self.m_selecedId == 2 then
    --     self.m_selecedHeroId = self.m_data.adjutant
    -- elseif self.m_selecedId >= 3 then
    --     self.m_selecedHeroId = self.m_data.executive
    -- end
    self.m_selecedHeroId = self.m_data.heroOrderList[self.m_selecedId]
    self:refreshOfficeMultiLabel(self.m_selecedId)
    --heroList
    --读取英雄数据创建左右滑动列表
    local subType = 0
    if self.m_data.subType then -- subType是后加的配置，可能没有，默认0全部显示
        local subTypes = string.split(self.m_data.subType, '|')
        subType = tonumber(subTypes[self.m_selecedId] or 0)
    end

    self.m_heroInfoTbl = self:getHeroInfoList()
    for k, v in ipairs(self.m_heroInfoTbl) do
        v.changedHeroId = self.m_changedHeroId
        v.isSuggested = self:isHeroSuggested(v.id)
        v.appoint_hero_level = self.appoint_hero_level
        v.obt = v.obtain and 1 or 0
        v.sug = v.isSuggested and 1 or 0
    end
     
    local mainCityLv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")
    local lvConfig = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "HeroGarrisonCasleLevel", "k1"))
    if lvConfig > 0 then

        if mainCityLv <= lvConfig then
            table.sort(self.m_heroInfoTbl, function(a,b)
                if a.obt == b.obt then
                    if a.sug == b.sug then
                        if atoi(a.level) == atoi(b.level) then
                            return atoi(a.id) > atoi(b.id)
                        else
                            return atoi(a.level) > atoi(b.level)
                        end
                    else
                        return atoi(a.sug) > atoi(b.sug)
                    end
                else 
                    return atoi(a.obt) > atoi(b.obt)
                end
            end)
        else
            table.sort(self.m_heroInfoTbl, function(a,b)
                if a.sug == b.sug then
                    return atoi(a.id) > atoi(b.id)
                else
                    return atoi(a.sug) > atoi(b.sug)
                end
            end)

        end
        
    end

    -- table.sort(self.m_heroInfoTbl , function(a,b)
    --      -- body
    --      --有没有最大
    --      local  aScoure = 0
    --      local  bScoure = 0
    --      aScoure =  a.obtain and  aScoure + 100 or  0
    --      bScoure =  b.obtain and  bScoure + 100 or  0
         
    --      aScoure =  a.isSuggested and  aScoure + 1 or  aScoure
    --      bScoure =  b.isSuggested and  bScoure + 1 or  bScoure
    --     --  if a.obtain then

    --     return  aScoure  > bScoure
    --     --     -- body
    --     --  end
    -- end)
   
    self.ui:setTableViewDataSource("m_heroListTableView", self.m_heroInfoTbl)
end

function HeroGarrisonEnterView:refreshView(  )
    self:refreshHeroListTableView()

    --buff
    self.ui.m_desLabel1:setString(getLang("169906"))
    self.ui.m_desLabel2:setString(getLang("169904"))
    self.ui.m_desLabel3:setString(getLang("169929"))
    self:refreshHeroBuffList()

    --head
    self.ui.m_headListNode:removeAllChildren()
    local viewSize = self.ui.m_headListNode:getContentSize()
    local cellWidth = 160
    local cellDeltaWidth = 30
    local isShowAll = 1
    local nowPosX = cellWidth * 0.5
    local posY = viewSize.height * 0.5
    local officeNum = HeroManager:getOfficeNumByOfficeId(self.m_data.id)
    -- if officeNum == 1 then
    --     nowPosX = 0
    -- elseif officeNum == 2 then
    --     nowPosX = - (cellDeltaWidth + cellWidth) / 2
    -- elseif officeNum == 3 then
    --     nowPosX = - (cellDeltaWidth + cellWidth)
    -- end

    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(kCCScrollViewDirectionHorizontal)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    -- scrollView:setPosition(cc.p(50, 130))
    scrollView:setContentSize(cc.size((cellWidth + cellDeltaWidth) * officeNum, viewSize.height))
    self.ui.m_headListNode:addChild(scrollView)
    self.m_scrollView = scrollView

    local tmpSubTypes = {}
    local bOpen = CCCommonUtilsForLua:isFunOpenByKey("new_general_office")
    if self.m_data.subType then -- subType是后加的配置，可能没有，默认0全部显示
        tmpSubTypes = string.split(self.m_data.subType, '|')
    end
    for i=1,officeNum do
        local bCreate = true
        if bOpen==false and tmpSubTypes[i] and tmpSubTypes[i] ~="0" then
            bCreate = false
        end
        if bCreate then
            local heroCell = Drequire("game.hero.NewHeroGarrison.HeroGarrisonHeadCell"):create(self.m_data, isShowAll ,i , self.m_selecedId)
            heroCell:setPosition(nowPosX, posY)
            self.m_scrollView:addChild(heroCell)
            nowPosX = nowPosX + (cellDeltaWidth + cellWidth)
        end
    end

end

function HeroGarrisonEnterView:onTouchBegan(x, y)
    return true
end
function HeroGarrisonEnterView:onTouchEnded(x, y)

end

function HeroGarrisonEnterView:refreshHeroBuffList(  )
    if self.m_changedHeroId and self.m_selecedHeroId and self.m_changedHeroId ~= "" and tonumber(self.m_changedHeroId) == tonumber(self.m_selecedHeroId) then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_appointButton, getLang("169927"))
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_appointButton, getLang("169912"))
    end
    if self.m_changedHeroId then
        local info = HeroManager.getHeroInfoById(self.m_changedHeroId)
        if info then
            self.m_changedHeroLevel = info.level or 0
        end
    end
    local labelData = HeroManager:getLabelData(1, self.m_data.id )
    for k,v in pairs(labelData) do
        v.selecedHeroId = self.m_selecedHeroId
        v.changedHeroId = self.m_changedHeroId
        v.selecedId = self.m_selecedId
        v.isShowOrigin = 0
    end
    self.ui:setTableViewDataSource("m_buffListTableView" , labelData)
end

function HeroGarrisonEnterView:getChangedCellTouchedBack( dict )
    if self.m_officeRecommendOpen and self.ui.m_btnHeroRecommend:isEnabled() then
        return
    end
    
    -- local dict = dictToLuaTable(ref)
    if dict == nil then
        return
    end
    if dict.heroId and dict.heroId ~= "" and self.m_changedHeroId ~= tonumber(dict.heroId) and dict.cellId then
        self.m_changedHeroId = dict.heroId
        self.m_changedId = tonumber(dict.cellId)
        self.m_changedHeroLevel = dict.heroLevel
        self:refreshHeroBuffList()
    end
end

function HeroGarrisonEnterView:refreshOfficeMultiLabel( officeLevel )
    if HeroManager.heroOfficeMult1 and HeroManager.heroOfficeMult2 and HeroManager.heroOfficeMult3 then
        local labelTitle = getLang("169907")
        local labelMultiNum = HeroManager.heroOfficeMult1
        local tmpIdx = tonumber(officeLevel)
        if tonumber(officeLevel) == 1 then
        elseif tonumber(officeLevel) == 2 then
            -- labelMultiNum = HeroManager.heroOfficeMult2
            labelTitle = getLang("169908")
        elseif tonumber(officeLevel) >= 3 then
            -- labelMultiNum = HeroManager.heroOfficeMult3
            labelTitle = getLang("169909")
        end
        if HeroManager.heroOfficeMult[tmpIdx] then
            labelMultiNum = HeroManager.heroOfficeMult[tmpIdx]
        end
        labelMultiNum = string.format("%.2f",(labelMultiNum * 100)) .. "%"
        self.ui.m_heroMultiLabel:setString(getLang("169928" , labelTitle , labelMultiNum))

        local subType = 0
        if self.m_data.subType then -- subType是后加的配置，可能没有，默认0全部显示
            local subTypes = string.split(self.m_data.subType, '|')
            subType = tonumber(subTypes[self.m_selecedId] or 0)
        end
        if subType ~= 0 then
            self.ui.m_heroNoticeLabel:setString(getLang("169955"))
        else
            self.ui.m_heroNoticeLabel:setString("")
        end
    end
end

function HeroGarrisonEnterView:getCellTouchedBack( ref )
    local dict = dictToLuaTable(ref)
    if dict == nil then
        return
    end
    if dict.officeLevel and dict.officeLevel ~= "" then
        self.m_selecedId = tonumber(dict.officeLevel)
        self:refreshOfficeMultiLabel(tonumber(dict.officeLevel))
    end
    if dict.heroId then
        self.m_selecedHeroId = dict.heroId
        self:refreshHeroBuffList()
    end
    
    self:refreshHeroListTableView()
end

function HeroGarrisonEnterView:getInfoBack(ref )
    local dict = dictToLuaTable(ref)
    if dict == nil then
        return
    end
    self.m_data = nil
    local heroOfficeData = HeroManager:refreshOfficeInfo(dict.heroOffice)
    for k,v in pairs(heroOfficeData) do
        if v.id and tonumber(v.id) == tonumber(self.m_id) then
            v.isSelected = self.m_selecedId
            self.m_data = v
        end
    end
    for k,v in pairs(heroOfficeData) do
        if v.id and tonumber(v.id) == 53830 then
            CCSafeNotificationCenter:postNotification("UpdateGarrisonHeroState")
            break
        end
    end
    self:refreshView()
end

function HeroGarrisonEnterView:getHeroInfoList()
    local heroInfoTbl = {}
    local sortById = nil
    local subType = 0
    if self.m_data.subType then -- subType是后加的配置，可能没有，默认0全部显示
        local subTypes = string.split(self.m_data.subType, '|')
        subType = tonumber(subTypes[self.m_data.isSelected] or 0)
    end
    local dataListAll = HeroManager.getHeroInfo()
    for k,v in pairs(dataListAll) do
        if v.obtain == true and tonumber(v.subtype) >= subType then
            if v.state == HeroState.Free or v.state == HeroState.Office then
                table.insert(heroInfoTbl,v)
            end
        end
    end
    if CCCommonUtilsForLua:isFunOpenByKey("general_office_optimize") then
        if self.m_data.suggest_hero then
            self._suggestHeros = string.split(self.m_data.suggest_hero, '|')
            self._suggestHerosMap = {}
            -- self._suggestHeros = {"53500", "53502", "53503", "53510", "53511", "53515", "53516", "53525", "53526"}
            for k, v in ipairs(self._suggestHeros) do
                self._suggestHerosMap[v] = k
                local heroInfo = HeroManager.getHeroInfoById(v)
                if heroInfo then
                    if heroInfo.obtain and (heroInfo.state == HeroState.Free or heroInfo.state == HeroState.Office) then
                        table.insertUnique(heroInfoTbl, heroInfo)
                    elseif not heroInfo.obtain then
                        table.insertUnique(heroInfoTbl, heroInfo)
                    end
                end
            end
        end

        --排序规则：1.当前官职已任命 > 2.推荐 > 3.空闲 > 4.其他官职已任命
        sortById = function(a,b)
            local a_suggested = self:isHeroSuggested(a.id)
            local b_suggested = self:isHeroSuggested(b.id)
            local a_inCurOffice = self:getheroOfficeTitleByHeroId(a.id) == self.m_data.name
            local b_inCurOffice = self:getheroOfficeTitleByHeroId(b.id) == self.m_data.name

            if a_inCurOffice ~= b_inCurOffice then                  --当前官职已任命在最前
                return a_inCurOffice
            elseif a_inCurOffice then                               --当前官职已任命按位置
                local aOfficeInfo = a.singleHeroOfficeInfo
                local bOfficeInfo = b.singleHeroOfficeInfo
                if aOfficeInfo ~= nil and bOfficeInfo~=nil then
                    return aOfficeInfo.position < bOfficeInfo.position
                else
                    return tonumber(a.level) > tonumber(b.level)
                end
            elseif a_suggested ~= b_suggested then                  --没任命的按推荐
                return a_suggested
            elseif a_suggested then                                 --都推荐了按配置顺序
                return self:getSuggestOrder(a.id) < self:getSuggestOrder(b.id)
            elseif (a.state == HeroState.Free) ~= (b.state == HeroState.Free) then      --任命、推荐后面的按空闲状态和等级
                return a.state == HeroState.Free
            else
                return tonumber(a.level) > tonumber(b.level)
            end
        end
    else
        --self.m_data.name 当前官职名称
        --排序规则：1.当前官职已任命 > 2.空闲 > 3.其他官职已任命  （同级别2,3:等级大小   1:官职大小）
        sortById = function(a,b)
            local a_title = self:getheroOfficeTitleByHeroId(a.id)
            local b_title = self:getheroOfficeTitleByHeroId(b.id)
            
            if a_title == self.m_data.name and b_title == self.m_data.name then
                local aOfficeInfo = a.singleHeroOfficeInfo
                local bOfficeInfo = b.singleHeroOfficeInfo
                if aOfficeInfo ~= nil and bOfficeInfo~=nil then
                    return aOfficeInfo.position < bOfficeInfo.position
                else
                    return tonumber(a.level) > tonumber(b.level)
                end
            elseif a_title == self.m_data.name then
                return true
            elseif b_title == self.m_data.name then
                return false
            end
            if a_title == "" and b_title == "" then
                return tonumber(a.level) > tonumber(b.level)
            else
                if a.state == HeroState.Free then
                    return true
                elseif b.state == HeroState.Free then
                    return false
                else
                     return tonumber(a.level) > tonumber(b.level)
                end          
            end
        end
    end

    table.sort(heroInfoTbl,sortById)
    return heroInfoTbl
end

function HeroGarrisonEnterView:isHeroSuggested(heroId)
    -- 排序优化
    if self._suggestHerosMap then
        return self._suggestHerosMap[heroId] and true or false
    end

    return false
end

function HeroGarrisonEnterView:getSuggestOrder(heroId)
    -- 排序优化
    if self._suggestHerosMap then
        return self._suggestHerosMap[heroId] or MAX_SUGGEST_ORDER
    end

    return MAX_SUGGEST_ORDER
end

function HeroGarrisonEnterView:onEnter()
    registerScriptObserver(self, self.getInfoBack, "HeroOffice_EnterView_Refresh")
    registerScriptObserver(self, self.getCellTouchedBack, "heroGarrison_Head_Touched")
    -- registerScriptObserver(self, self.getChangedCellTouchedBack, "heroGarrison_ChangedHead_Touched")
    gNotifierCenter:listen("heroGarrison_ChangedHead_Touched", self.getChangedCellTouchedBack, self)
    registerScriptObserver(self, self.refreshHeroListTableView, MSG_TOOL_CHANGE)
    registerScriptObserver(self, self.refreshHeroListTableView, "hero_info_refresh")
    UIComponent:call("showPopupView", 1)
    if self.beNewIn == true then
        self:refreshView()
        self.beNewIn = false
    end
end

function HeroGarrisonEnterView:onExit()
    unregisterScriptObserver(self, "HeroOffice_EnterView_Refresh")
    unregisterScriptObserver(self, "heroGarrison_Head_Touched")
    -- unregisterScriptObserver(self, "heroGarrison_ChangedHead_Touched")
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    unregisterScriptObserver(self, "hero_info_refresh")
    gNotifierCenter:ignoreScope(self)
    self.beNewIn = true
end

function HeroGarrisonEnterView:onAppointButtonClick(  )
    if tonumber(self.m_selecedHeroId) == tonumber(self.m_changedHeroId) then
        local cmd = HeroOfficeRemoveCmd.create(self.m_changedHeroId)
        cmd:send()
    else
        -- local positionName = "master"
        -- if self.m_selecedId == 1 then
        -- elseif self.m_selecedId == 2 then
        --     positionName = "adjutant"
        -- elseif self.m_selecedId >= 3 then
        --     positionName = "executive"
        -- end
        if self.appoint_hero_level > 0 and self.m_changedHeroLevel < self.appoint_hero_level then
            LuaController:flyHint("", "", getLang("83693"))
            return 
        end
        local cmd = HeroOfficeAppointCmd.create(self.m_changedHeroId , self.m_id , self.m_selecedId)
        cmd:send()
    end
end

function HeroGarrisonEnterView:onHeroButtonClick( )
    local lua_path = "game.hero.NewUI_v2.HeroListView"
    local view = Drequire(lua_path):create(1) --1：英雄殿堂
    PopupViewController:call("addPopupInView", view)
end

function HeroGarrisonEnterView:onRightButtonClick(  )
    if self.m_officeRecommendOpen and not self.ui.m_btnEquipRecommend:isEnabled() then
        self.m_tableCircle:moveNextCell(self.m_selSuitIndex + 1)
    end
end

function HeroGarrisonEnterView:onLeftButtonClick(  )
    if self.m_officeRecommendOpen and not self.ui.m_btnEquipRecommend:isEnabled() then
        self.m_tableCircle:moveNextCell(self.m_selSuitIndex - 1)
    end
end

function HeroGarrisonEnterView:onHelpBtnClick(  )
    FaqHelper:call("showSingleFAQ", "45275")
end

function HeroGarrisonEnterView:initSuitEquipArr()
    self.m_suitEquipArr = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("office_recommend_equip")
    for _, config in pairs(xmlData or {}) do
        if config.officeId == self.m_data.id then
            local suitVec = string.split(config.suit_group, "|")
            for _, suit in ipairs(suitVec) do
                local equipVec = string.split(suit, ";")
                local suitEquips = {}
                for _, equipId in ipairs(equipVec) do
                    table.insert(suitEquips, equipId)
        
                    if not suitEquips.suitId and #suitEquips > 0 then
                        suitEquips.suitId = CCCommonUtilsForLua:getPropByIdGroup("equipment", suitEquips[1], "suit_id")
                    end
                end
                table.insert(self.m_suitEquipArr, suitEquips)
            end
            break
        end
    end
end

function HeroGarrisonEnterView:initRecommendTableView()
    if not self.m_suitEquipArr or #self.m_suitEquipArr == 0 then
        self.ui.m_btnEquipRecommend:setVisible(false)
        return
    end

    self.ui.m_btnEquipRecommend:setVisible(true)

    local listViewSize = self.ui.m_pageRoot:getContentSize()

    local function createFunc(index)
        local retView = Drequire("game.hero.NewHeroGarrison.HeroRecommendEquipCell"):create({
                    viewSize = listViewSize, 
                    itemData = self.m_suitEquipArr[index+1],
                    index = index
                }, self)
        return retView
    end

    local function refreshFunc(cell, index)
        cell:refreshCell({
                itemData = self.m_suitEquipArr[index+1],
                index = index
            })
    end

    local function cellMoveEvent(cell, index)
        self.m_selSuitIndex = index
    end

    local function cellTouchedEvent(cell, index)
        return
    end

    self.m_tableCircle = Drequire("game.utility.TableViewCircle").new({
        size        = listViewSize,
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellTouchedEvent = cellTouchedEvent,
        cellNum     = #self.m_suitEquipArr,
        cellSize    = listViewSize,
    })

    self.ui.m_pageRoot:addChild(self.m_tableCircle)
    self.m_selSuitIndex = 0
end

function HeroGarrisonEnterView:onClickHeroRecommend()
    -- 英雄推荐
    self.ui.m_btnHeroRecommend:setEnabled(false)
    self.ui.m_btnEquipRecommend:setEnabled(true)
    self.ui.m_heroListTableView:setVisible(true)
    self.ui.m_heroMultiLabel:setVisible(true)
    self.ui.m_heroButton:setVisible(true)
    self.ui.m_appointButton:setVisible(true)

    self.ui.m_equipRecRoot:setVisible(false)
    if self.m_tableCircle then
        self.m_tableCircle:setTableTouchEnabled(false)
    end
end

function HeroGarrisonEnterView:onClickEquipRecommend()
    -- 装备推荐
    self.ui.m_btnHeroRecommend:setEnabled(true)
    self.ui.m_btnEquipRecommend:setEnabled(false)
    self.ui.m_heroListTableView:setVisible(false)
    self.ui.m_heroMultiLabel:setVisible(false)
    self.ui.m_heroButton:setVisible(false)
    self.ui.m_appointButton:setVisible(false)

    self.ui.m_equipRecRoot:setVisible(true)
    if self.m_tableCircle then
        self.m_tableCircle:setTableTouchEnabled(true)
    end
end

function HeroGarrisonEnterView:onClickEquipBag()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("EquipmentBagView"), "name")
    dict:setObject(CCString:create("0"), "isFromWorkshop")
    dict:setObject(CCString:create("1"), "defaultTab")
    LuaController:call("openPopViewInLua", dict)
end

function HeroGarrisonEnterView:onClickForging()
    if isFunOpenByKey("EquipmentAndObsidian_v2021") then
        local view = Drequire("game.equipment.NewEquip.NewSuitListView_v2021"):create()
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.equipment.NewEquip.NewSuitListView"):create()
        PopupViewController:addPopupInView(view)
    end
end

-- 获取引导结点
function HeroGarrisonEnterView:getGuideNode( key )
	if key == 'AC_back' then
		return UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
	end
end
return HeroGarrisonEnterView