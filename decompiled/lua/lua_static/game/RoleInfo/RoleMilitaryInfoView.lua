--[[
    RoleMilitaryInfoView
    领主详情-军事能力-界面
]]
local DragonState = {
    Dragon_UnActive = 0, -- 未激活
    Dragon_Hatching = 1, -- 孵化中
    Dragon_Hatched  = 2,  -- 孵化完成
    Dragon_Normal   = 3,   -- 正常状态
};

local HERO_TAB_TYPE = {
    HERO_TAB_ALL     = 0, -- 全部
    HERO_TAB_COMBAT  = 1, -- 战斗
    HERO_TAB_DEV     = 2, -- 发展
    HERO_TAB_SUPPORT = 3, -- 辅助
}

-- 选英雄、龙、阵法打点
local LOG_ROLE_MILITARY_HERO      = "logRoleMilitaryHero"
local LOG_ROLE_MILITARY_DRAGON    = "logRoleMilitaryDragon"
local LOG_ROLE_MILITARY_AORMATION = "logRoleMilitaryAormation"

local RoleMilitaryController = require("game.RoleInfo.RoleMilitaryController")


local RoleMilitaryInfoView = class("RoleMilitaryInfoView", cc.Layer)

function RoleMilitaryInfoView:create(viewSize)
    local view = RoleMilitaryInfoView.new()
    local size = CCCommonUtilsForLua:isIosAndroidPad() and CCSize(viewSize.width/2.4,viewSize.height/2.4) or viewSize
    Drequire("game.RoleInfo.RoleMilitaryInfoView_ui"):create(view, 0, size)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function RoleMilitaryInfoView:ctor()
    self.m_heroId = ""
    self.m_aormationId = ""
    self.m_dragonIndex = -1
    self.m_open_state = {}
end

function RoleMilitaryInfoView:initView(viewSize)
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.m_militaryInfoNode:setScale(2.4)
    end

    local power_military = CCCommonUtilsForLua:getGroupByKey("power_military")
    self.m_dataTable = {}
    self.m_dataMap = {}
    for key, value in pairs(power_military) do
        local lordDetails_id = value["lordDetails_id"]
        if not self.m_dataMap[lordDetails_id] or not self.m_dataMap[lordDetails_id].data then
            self.m_dataMap[lordDetails_id] = {data = {}, lordDetails_id = tonumber(lordDetails_id), effort_name=value["effort_name"]}
        end
        table.insert(self.m_dataMap[lordDetails_id].data, value)
    end

    local speName = "icon_battle_head_book.png"
    local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(speName)
    self.ui.m_aormationSpr:setSpriteFrame(pFrame)
    
    self:setHero(CCString:create(""))
    self:setDragonUI(CCInteger:create(-1))
    self:setAormationInfoUI(CCString:create(""))
    self:initTableViewUI()
    return true
end

function RoleMilitaryInfoView:initTableViewUI()
    self.m_buffTableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
    self.m_buffTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_buffTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_buffTableView:setDelegate()
    self.m_buffTableView:registerScriptHandler(function(tab, cell) self:buffTableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
    self.m_buffTableView:registerScriptHandler(function(table, idx) return self:buffCellSizeForTable(table, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_buffTableView:registerScriptHandler(function(table, idx) return self:buffTableCellAtIndex(table, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_buffTableView:registerScriptHandler(function(table) return self:buffNumberOfCellsInTableView(table) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_buffTableView)
end

function RoleMilitaryInfoView:onEnter()
    self:updateMilitaryInfo()

    registerScriptObserver(self, self.setHero               , MessageType.MSG_BATTLEHERO_SELECTED_HERO)
    registerScriptObserver(self, self.setDragon             , MessageType.MSG_BATTLEHERO_SELECTED_DRAGON)
    registerScriptObserver(self, self.setAormationInfo      , MessageType.MSG_BATTLEVIEW_AORMATION)
    registerScriptObserver(self, self.updateTableView       , "RoleMilitaryInfoView.updateTableView")

    -- self:refreshView()
end

function RoleMilitaryInfoView:onExit()
    unregisterScriptObserver(self, MessageType.MSG_BATTLEHERO_SELECTED_HERO)
    unregisterScriptObserver(self, MessageType.MSG_BATTLEHERO_SELECTED_DRAGON)
    unregisterScriptObserver(self, MessageType.MSG_BATTLEVIEW_AORMATION)
    unregisterScriptObserver(self, "RoleMilitaryInfoView.updateTableView")
end

function RoleMilitaryInfoView:onClickHeroBtn()
    if (FunBuildController:call("getMainCityLv") < GlobalData:call("shared"):getProperty("heroMarchMainCityLvLimit")) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang_1("169685", CC_ITOA(GlobalData:call("shared"):getProperty("heroMarchMainCityLvLimit"))))
        return
    end


    local arr = nil
    local type = SOILDERTYPE.HERO; -- C++ SOILDERTYPE.HERO
    arr = arrayToLuaTable(getCanMarchHeroId())

    local count = 0
    local idVec = {}
    for index, value in ipairs(arr) do
        if value ~= nil then
            table.insert(idVec, value)
            local heroInfo = HeroManager.getHeroInfoById(value);
            if heroInfo ~= nil then
                local battle = tonumber(heroInfo["battle"])
                if battle == 1 then
                    count = count + 1
                end
            end
        end
    end

    if #idVec == 1 then
        if (count == 0) then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("169683"))
            return
        end

        if (self.m_heroId == "") then
            self:setHero(CCString:create(idVec[1]))
        else
            self:setHero(CCString:create(""))
        end
        return
    end

    if (#idVec <= 0) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("169684"))
        return
    end

    if CCCommonUtilsForLua:isFunOpenByKey("role_power_military_hero") then
        local view = Drequire("game.RoleInfo.RoleChangeHeroView"):create(self.m_heroId, self.m_dataTable, self)
        PopupViewController:addPopupView(view)
    else
        local selectIndex = -1
        for index, value in ipairs(idVec) do
            if self.m_heroId == value then
                selectIndex = index
                break
            end
        end

        local dict = CCDictionary:create()
        dict:setObject(CCString:create("OpenBattleHeroSelectView"), "name")
        dict:setObject(CCString:create(type), "type")
        dict:setObject(CCString:create(selectIndex), "selectIndex")
        dict:setObject(CCString:create(HERO_TAB_TYPE.HERO_TAB_ALL), "heroTabType")
        dict:setObject(CCString:create("false"), "isFormation")
        dict:setObject(CCString:create(self.m_heroId), "heroId")
        LuaController:call("openPopViewInLua", dict)
        -- PopupViewController::getInstance()->addPopupView(BattleHeroSelectView::create(HERO,selectIndex, HERO_TAB_ALL, false, m_heroId));
    end
end

function RoleMilitaryInfoView:onClickDelHero()
    self:setHero(CCString:create(""))
end

function RoleMilitaryInfoView:onClickDragonBtn()
    if (not CCCommonUtilsForLua:isFunOpenByKey("dragon_battle")) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("169042"))  -- 开关没开
        return
    end

    local dragons = DragonController:call("getDragonVector")
    local indexVec = {}
    for index, value in ipairs(dragons) do
        if (value:call("getInMarch") == false and value:call("getObtain") and value:call("getState") == DragonState.Dragon_Normal) then
            table.insert(indexVec, index)
        end
    end

    if (self:checkPlayerDragonCount() and #indexVec == 1) then
        local dragonConfig = DragonController:call("getInstance"):call("getDragonDataConfig")
        if (not self:checkPlayerDragonLevel() and #dragonConfig > 5) then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang_1("169043", dragonConfig[6]))  -- DragonController::getInstance()->dragonConfig[5]
            return;
        end

        local dragonInfo = dragons[indexVec[1]]
        -- 139341  龙处于驻守状态，无法出征
        if (dragonInfo:call("getUseFlag") == 1) then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("139341"))
            return
        end

        if (self.m_dragonIndex == -1) then
            self:setDragon(CCInteger:create(indexVec[1]-1))
        else
            self:setDragon(CCInteger:create(-1))
        end
        return
    end

    if (#indexVec <= 0) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("169044"))  -- 所有龙都已经出征
        return
    end

    -- if (self:checkDragonAtDestnation()) then
    --     CCCommonUtilsForLua:call("flyHint", "", "", _lang("168033"))  -- 目标点已经有龙
    --     return
    -- end

    local selectIndex = -1
    for index, value in ipairs(indexVec) do 
        if (self.m_dragonIndex == value-1) then
            selectIndex = index-1
            break
        end
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("OpenBattleHeroSelectView"), "name")
    dict:setObject(CCString:create(SOILDERTYPE.DRAGON), "type")
    dict:setObject(CCString:create(selectIndex), "selectIndex")
    dict:setObject(CCString:create(HERO_TAB_TYPE.HERO_TAB_COMBAT), "heroTabType")
    dict:setObject(CCString:create("false"), "isFormation")
    dict:setObject(CCString:create(""), "heroId")
    LuaController:call("openPopViewInLua", dict)
end

function RoleMilitaryInfoView:checkPlayerDragonCount()
    local ret = false
    local dragons = DragonController:call("getDragonVector")
    local count = 0
    for index, value in ipairs(dragons) do
        if (value:call("getState") == DragonState.Dragon_Normal) then
            if count ~= 0 then  -- 没有必要遍历完
                return false
            end
            count = count + 1
        end
    end

    if (count == 1) then
        ret = true
    end

    return ret
end

function RoleMilitaryInfoView:checkPlayerDragonLevel()
    local dragons = DragonController:call("getDragonVector")

    if (#dragons == 0) then
        return false
    end

    local dragonConfig = DragonController:call("getInstance"):call("getDragonDataConfig")
    if #dragonConfig <= 5 then
        return false
    end

    if (dragons[1]:call("getLevel") < tonumber(dragonConfig[6])) then
        return false
    end

    return true
end

function RoleMilitaryInfoView:onClickDelDragon(pSender, event)
    self:setDragon(CCInteger:create(-1))
end

function RoleMilitaryInfoView:onClickAormation()

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.m_aormationId), "aormationId")
    dict:setObject(CCString:create("0"), "type") --1/选择守护阵法界面 0/出征选择
    if isFunOpenByKey('formation_train') then
        local view = Drequire("game.formationTrain.common.FTBattleView"):create(dict)
        PopupViewController:addPopupView(view)
    else
        local view = Drequire("game.TacticalDeploy.TacticalDepBattleView"):create(dict)
    	PopupViewController:addPopupView(view)
    end
end

-- 删除阵法
function RoleMilitaryInfoView:onClickDelBook(pSender, event)
    self:setAormationInfo(CCString:create(""))
end

function RoleMilitaryInfoView:setHero(ref)
    self:setHeroUI(ref)
    self:updateMilitaryInfo()
end

function RoleMilitaryInfoView:setHeroUI(ref)
    if (ref == nil) then
        return
    end

    self.m_heroId = ref:getCString()
    local heroInfo = HeroManager.getHeroInfoById(self.m_heroId)
    if (heroInfo and self.m_heroId ~= "") then
        self.ui.m_delHeroBtn:setVisible(true)
        local picName = heroInfo.pic

        --【Awen】英雄换装
        if (CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_chuzheng")) then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(self.m_heroId), "heroId")
            -- LuaController::getInstance()->fireEventRef("onHeroSkinEvent", "isHeroEquipSkin", &dict);
            require("game.hero.HeroSkinManager").getInstance():fireCommonEvent("isHeroEquipSkin", dict)

            local status = 0
            if (dict:objectForKey("isEquip")) then
                status = dict:valueForKey("isEquip"):intValue()
            end
            if(status == 1 and dict:objectForKey("skinId")) then
                picName = picName..dict:valueForKey("skinId"):getCString()
            end
        end

        picName = picName..".png"
        if (CCLoadSprite:call("getSF", picName) == nil) then
            picName = "hero_head_1.png"
        end

        local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
        self.ui.m_heroSpr:setSpriteFrame(pFrame)
        self.ui.m_heroSpr:setScale(0.85)
        local title = CCCommonUtilsForLua:getPropById(self.m_heroId, "title")
        title = _lang(title)
        self.ui.m_heroTxt:setString(title)
        -- self.ui.m_heroYesSpr:setVisible(true)
        self.ui.m_heroSprCover:setVisible(false)

        -- local cmd = Drequire("game.general.GeneralDetailCmdForHero").create(self.m_heroId)
        -- cmd:send()

    else
        self.ui.m_delHeroBtn:setVisible(false)
        local sprName = "icon_battle_head_hero.png"
        self.ui.m_heroSprCover:setVisible(true)
        local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
        self.ui.m_heroSpr:setSpriteFrame(pFrame)
        self.ui.m_heroTxt:setString(_lang("169041"))
        -- self.ui.m_heroYesSpr:setVisible(false)
        -- self.m_heroEffectMap = {}
        -- self:initPlayerStats()
    end
end

function RoleMilitaryInfoView:setDragon(ref)
    self:setDragonUI(ref)
    self:updateMilitaryInfo()
end

function RoleMilitaryInfoView:setDragonUI(ref)
    if (ref == nil) then
        return
    end

    self.m_dragonIndex = ref:getValue()
    local dragonInfo = DragonController:call("getInstance"):call("getDragonInfoByIndex", self.m_dragonIndex)
    if dragonInfo ~= nil then
        local picName = dragonInfo:call("getHeadPic")
        local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
        self.ui.m_dragonSpr:setSpriteFrame(pFrame)
        self.ui.m_dragonTxt:setString(_lang(dragonInfo:call("getName")))
        -- self.ui.m_dragonYesSpr:setVisible(true)
        self.m_dragonPower = dragonInfo:call("getPower")
        self.ui.m_delDragonBtn:setVisible(true)
        self.ui.m_dragonSprCover:setVisible(false)
    else
        local speName = "icon_battle_head_dragon.png"
        self.ui.m_dragonSprCover:setVisible(true)
        local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(speName)
        self.ui.m_dragonSpr:setSpriteFrame(pFrame)
        self.ui.m_dragonTxt:setString(_lang("169040"))
        -- self.ui.m_dragonYesSpr:setVisible(false)
        self.m_dragonPower = 0
        self.ui.m_delDragonBtn:setVisible(false)
    end
end

function RoleMilitaryInfoView:setAormationInfo(ref)
    self:setAormationInfoUI(ref)
    self:updateMilitaryInfo()
end

function RoleMilitaryInfoView:setAormationInfoUI(ref)
    if not ref then
        return
    end

    self.m_aormationId = ref:getCString()
    -- dump(self.m_aormationId, "self.m_aormationId")
    if (self.m_aormationId == "") then
        self.ui.txt_aormationName:setString(getLang("9700220")) -- 9700220=阵法选择
        -- self.m_aormationTxtNode:setVisible(false)
        self.ui.m_aormationSpr:setVisible(true)
        self.ui.m_aorSprCover:setVisible(true)
        self.ui.m_delBookBtn:setVisible(false)
        local speName = "icon_battle_head_book.png"
        local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(speName)
        self.ui.m_aormationSpr:setSpriteFrame(pFrame)
    else
        self.ui.m_delBookBtn:setVisible(true)
        self.ui.m_aorSprCover:setVisible(false)
        self.ui.m_aormationSpr:setVisible(true)
        local speName = "icon_battle_book.png"
        local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(speName)
        self.ui.m_aormationSpr:setSpriteFrame(pFrame)
        -- self.m_aormationTxtNode:setVisible(true)
        local name = ''
        if isFunOpenByKey('formation_train') then
            name = FormationTrainCtr:getInstance():getPageNameByIdx(self.m_aormationId)
        else
            CCCommonUtilsForLua:getPropByIdGroup("Aormation_info", self.m_aormationId, "name")
            name = _lang(name)
        end
        self.ui.txt_aormationName:setString(name)
    end
end

function RoleMilitaryInfoView:updateMilitaryInfo()
    local dragonUuid = "";
    local dragonInfo = DragonController:call("getInstance"):call("getDragonInfoByIndex", self.m_dragonIndex)
    if dragonInfo ~= nil then
        dragonUuid = dragonInfo:call("getUuid")
    end

    local params = {
        petDragonUid = dragonUuid,
        generalId    = self.m_heroId,
        aormationId  = self.m_aormationId,
    }

    RoleMilitaryController.getInstance():getMilitaryInfo(params)
end

function RoleMilitaryInfoView:updateTableView(param_dict)
    local params = dictToLuaTable(param_dict)
    -- dump(params["631"], "params 631")
    self.m_dataTable = RoleMilitaryController.getInstance():generateData(params)
    self.m_buffTableView:reloadData()
end

function RoleMilitaryInfoView:buffTableCellTouched(tab, cell)
	if (cell) then
		local node = cell:getChildByTag(666)
        if (node and node.touchEnable) then
            local realIdx = node.m_idx
            local oldWidth, oldHeight = self:buffCellSizeForTable(self.m_buffTableView, realIdx - 1)
            local offset = self.m_buffTableView:getContentOffset()

            if self.m_open_state[realIdx] == 1 then
                self.m_open_state[realIdx] = 0
            else
                self.m_open_state[realIdx] = 1
            end
            
            self.m_buffTableView:reloadData()
            local totalHeight = 0
            for i = #self.m_dataTable, 1, -1 do
                if i > realIdx then
                    local w, h = self:buffCellSizeForTable(self.m_buffTableView, i - 1)
                    totalHeight = totalHeight + h
                end
            end

            local curWidth, curHeight = self:buffCellSizeForTable(self.m_buffTableView, realIdx - 1)
            local viewHeight = self.m_buffTableView:getViewSize().height
            local deltaY = curHeight - (viewHeight - (totalHeight + offset.y) - oldHeight) - oldHeight
            offset.y = offset.y - deltaY

            local minOffset = self.m_buffTableView:minContainerOffset().y
            local maxOffset = self.m_buffTableView:maxContainerOffset().y
			if offset.y < minOffset then
				offset.y = minOffset
			end
			if offset.y > maxOffset then
				offset.y = maxOffset
			end
			self.m_buffTableView:setContentOffset(offset)
		end
	end
end

function RoleMilitaryInfoView:buffCellSizeForTable(table, idx)
	local real_idx = idx + 1
	if (real_idx > #self.m_dataTable) then
		return 0, 0
	end
	if self.m_open_state[real_idx] == 1 then
		local count = #(self.m_dataTable[real_idx].data or {})
		return 640, 85 + count * 50 + 45
	else
		return 640, 85
	end
end

function RoleMilitaryInfoView:buffTableCellAtIndex(table, idx)
	local real_idx = idx + 1
	if (real_idx > #self.m_dataTable) then
		return nil
	end

	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		node:setData(real_idx, self.m_dataTable[real_idx], self)
	else
		local node = Drequire("game.RoleInfo.RoleMilitaryInfoCell"):create(real_idx, self.m_dataTable[real_idx], self)
		if node then
			node:setTag(666)
			cell = cc.TableViewCell:create()
			cell:addChild(node)
		end
	end
	return cell
end

function RoleMilitaryInfoView:buffNumberOfCellsInTableView(table)
	return #self.m_dataTable
end


return RoleMilitaryInfoView
