--骑士军事能力配置界面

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

local UPDATE_TYPE = {
    Hero = 1,
    Dragon = 2,
    Aormation = 3,
    BattleBook = 4,
}

local KnightActMilitaryInfoView = class("KnightActMilitaryInfoView", PopupBaseView)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

function KnightActMilitaryInfoView:ctor(controller)
    utils.getExtendClass( "Template_ui" ):create(self,"KnightActMilitaryInfoView.ccbi",0,nil,true,{"onClickHeroBtn","onClickDelHero","onClickDragonBtn","onClickDelDragon",
    "onClickAormation","onClickDelBook"})

    self.m_controller = controller
    local militaryData = self.m_controller._militarySetting or {}
    -- dump(militaryData,"hxq militaryData is ")
    if militaryData.general then
        self.m_heroId = militaryData.general.generaId or ""
    end
    if militaryData.aormation then 
        self.m_aormationId = militaryData.aormation.aormationId or ""
    end
    if BattleBookCtl.getInstance():isWearZhenFaOpen() and militaryData.battleBook then
        self.battleBookUuid = militaryData.battleBook.battleBookUuid or ""
    end
    
    
    if militaryData.dragonObj then
        local dragonUuid = militaryData.dragonObj.dragonUuid or ""
        if not string.isNilOrEmpty(dragonUuid) then
            self.m_dragonIndex = DragonController:call("getDragonIndexByUuid", dragonUuid)
        else
            self.m_dragonIndex = -1
        end
    end
    self:initView()
end

function KnightActMilitaryInfoView:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    self.ui.m_tipsLbl:setString(getLang("681984"))
    self.ui.m_pLabelTTF11:setString(getLang("681985"))
    self.m_dataTable = {}    

    local speName = "icon_battle_head_book.png"
    local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(speName)
    self.ui.m_aormationSpr:setSpriteFrame(pFrame)
    
    self:setDragonUI(CCInteger:create(self.m_dragonIndex or -1))
    self:setAormationInfoUI(CCString:create(self.m_aormationId or ""))
    
    self:setHeroUI(CCString:create(self.m_heroId or ""))
    if not string.isNilOrEmpty(self.battleBookUuid) then
        self:setBattleBookUI(CCString:create(self.battleBookUuid))
    end
    self:initTableViewUI()
    self:updateTableView()
    return true
end

function KnightActMilitaryInfoView:initTableViewUI()
    self.m_buffTableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
    self.m_buffTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_buffTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_buffTableView:setDelegate()
    self.m_buffTableView:registerScriptHandler(function(table, idx) return self:buffCellSizeForTable(table, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_buffTableView:registerScriptHandler(function(table, idx) return self:buffTableCellAtIndex(table, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_buffTableView:registerScriptHandler(function(table) return self:buffNumberOfCellsInTableView(table) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_buffTableView)
end

function KnightActMilitaryInfoView:onEnter()
    self:call("setTitleName",getLang("681983"))
    registerScriptObserver(self, self.setHero               , MessageType.MSG_BATTLEHERO_SELECTED_HERO)
    registerScriptObserver(self, self.setDragon             , MessageType.MSG_BATTLEHERO_SELECTED_DRAGON)
    registerScriptObserver(self, self.setAormationInfo      , MessageType.MSG_BATTLEVIEW_AORMATION)
    registerScriptObserver(self, self.setBattleBook     ,"msg_battleview_bookUuid")
    registerScriptObserver(self, self.updateTableView       , KnightActConstData.NOTIFI.updateMilitaryView)
end

function KnightActMilitaryInfoView:onExit()
    unregisterScriptObserver(self, MessageType.MSG_BATTLEHERO_SELECTED_HERO)
    unregisterScriptObserver(self, MessageType.MSG_BATTLEHERO_SELECTED_DRAGON)
    unregisterScriptObserver(self, MessageType.MSG_BATTLEVIEW_AORMATION)
    unregisterScriptObserver(self, "msg_battleview_bookUuid")
    unregisterScriptObserver(self, KnightActConstData.NOTIFI.updateMilitaryView)
end

function KnightActMilitaryInfoView:onClickHeroBtn()
    if (FunBuildController:call("getMainCityLv") < GlobalData:call("shared"):getProperty("heroMarchMainCityLvLimit")) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang_1("169685", CC_ITOA(GlobalData:call("shared"):getProperty("heroMarchMainCityLvLimit"))))
        return
    end

    
    local arr = nil
    local type = SOILDERTYPE.HERO;
    arr = arrayToLuaTable(getAllSortedAndObtainedHeroId())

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
    dict:setObject(CCString:create("true"),"ignoreState")
    LuaController:call("openPopViewInLua", dict)
end

function KnightActMilitaryInfoView:onClickDelHero()
    self:setHero(CCString:create(""))
end

function KnightActMilitaryInfoView:onClickDragonBtn()
    if (not CCCommonUtilsForLua:isFunOpenByKey("dragon_battle")) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("169042"))  -- 开关没开
        return
    end

    local dragons = DragonController:call("getDragonVector")
    local indexVec = {}
    for index, value in ipairs(dragons) do
        --已激活就可以
        if (value:call("getObtain") and value:call("getState") == DragonState.Dragon_Normal) then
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
        if (self.m_dragonIndex == -1) then
            self:setDragon(CCInteger:create(indexVec[1]-1))
        else
            self:setDragon(CCInteger:create(-1))
        end
        return
    end

    if (#indexVec <= 0) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("169044"))  --您的城堡内没有龙可出征
        return
    end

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
    dict:setObject(CCString:create("true"),"ignoreState")
    LuaController:call("openPopViewInLua", dict)
end

function KnightActMilitaryInfoView:checkPlayerDragonCount()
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

function KnightActMilitaryInfoView:checkPlayerDragonLevel()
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

function KnightActMilitaryInfoView:onClickDelDragon(pSender, event)
    self:setDragon(CCInteger:create(-1))
end

function KnightActMilitaryInfoView:onClickAormation()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.m_aormationId), "aormationId")    
    dict:setObject(CCString:create("Knight"), "type")
    if BattleBookCtl.getInstance():isWearZhenFaOpen() then
        --战技书替换阵法佩戴
        BattleBookCtl.getInstance():showBattleBookSelectView(self.battleBookUuid,dict)
        return
    end
    local view = Drequire("game.formationTrain.common.FTBattleView"):create(dict)
    PopupViewController:addPopupView(view)
end

-- 删除阵法
function KnightActMilitaryInfoView:onClickDelBook(pSender, event)
    if not string.isNilOrEmpty(self.m_aormationId) then
        self:setAormationInfo(CCString:create(""))
    end
   
    if not string.isNilOrEmpty(self.battleBookUuid) then
        self:setBattleBook(CCString:create(""))
    end
   
end

function KnightActMilitaryInfoView:setHero(ref)
    self:setHeroUI(ref)
    self:updateMilitaryInfo(UPDATE_TYPE.Hero)
end

function KnightActMilitaryInfoView:setHeroUI(ref)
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

function KnightActMilitaryInfoView:setDragon(ref)
    self:setDragonUI(ref)
    self:updateMilitaryInfo(UPDATE_TYPE.Dragon)
end

function KnightActMilitaryInfoView:setDragonUI(ref)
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
function KnightActMilitaryInfoView:setBattleBook(ref)
    if not BattleBookCtl.getInstance():isWearZhenFaOpen() then
        return
    end
    self.m_aormationId = ""
    self:setBattleBookUI(ref)
    self:updateMilitaryInfo(UPDATE_TYPE.BattleBook)
    self:updateMilitaryInfo(UPDATE_TYPE.Aormation)
end
function KnightActMilitaryInfoView:setBattleBookUI(ref)
    
    if  not ref then
        return
    end
    self.battleBookUuid = ref:getCString()
   
    self.ui.m_aormationSpr:removeAllChildren()
    if (self.battleBookUuid == "") then
        self.ui.txt_aormationName:setString(getLang("9700220")) -- 9700220=阵法选择
        self.ui.m_aormationSpr:setVisible(false)
        self.ui.m_aorSprCover:setVisible(true)
        self.ui.m_delBookBtn:setVisible(false)
    else
        self.ui.m_delBookBtn:setVisible(true)
        self.ui.m_aorSprCover:setVisible(false)
        self.ui.m_aormationSpr:setVisible(true)
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("set_book_name_pic"), "action")
        dict:setObject(CCString:create(self.battleBookUuid), "battleBookUuid")
        dict:setObject(self.ui.m_aormationSpr, "bookSpr")
        BattleBookCtl.getInstance():todoBattleBook(dict)
        self.ui.txt_aormationName:setString(dict:objectForKey("bookName"):getCString())
    end
end
function KnightActMilitaryInfoView:setAormationInfo(ref)
    self.battleBookUuid = ""
    self:setAormationInfoUI(ref)
    self:updateMilitaryInfo(UPDATE_TYPE.Aormation)
    self:updateMilitaryInfo(UPDATE_TYPE.BattleBook)
end

function KnightActMilitaryInfoView:setAormationInfoUI(ref)
    if not ref then
        return
    end
    self.ui.m_aormationSpr:setScale(1)
    self.m_aormationId = ref:getCString()
    -- dump(self.m_aormationId, "self.m_aormationId")
    self.ui.m_aormationSpr:removeAllChildren()
    if (self.m_aormationId == "") then
        self.ui.txt_aormationName:setString(getLang("9700220")) -- 9700220=阵法选择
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

function KnightActMilitaryInfoView:updateMilitaryInfo(type)
    if not type then
        return
    end
    local id
    if type == UPDATE_TYPE.Hero then
        id = self.m_heroId
    elseif type == UPDATE_TYPE.Dragon then
        local dragonUuid = "";
        local dragonInfo = DragonController:call("getInstance"):call("getDragonInfoByIndex", self.m_dragonIndex)
        if dragonInfo ~= nil then
            dragonUuid = dragonInfo:call("getUuid")
        end
        id = dragonUuid
    elseif type == UPDATE_TYPE.Aormation then
        id = self.m_aormationId
    elseif type == UPDATE_TYPE.BattleBook then
        id = self.battleBookUuid
    end
    self.m_controller:reqChangeMilitaryProp(type,id)
end

function KnightActMilitaryInfoView:updateTableView()
    self.m_dataTable = {}
    --当前最新数据
    local newSettingData = self.m_controller:getMilitaryEffectData()    
    --上一次的数据 
    if not self.oldSettingData then
        self.oldSettingData = clone(newSettingData)
    end
    for id,v in pairs(newSettingData) do
        local oldValue = atoi(self.oldSettingData[id].total)
        local value = atoi(v.total)
        local name = CCCommonUtilsForLua:getPropByIdGroup("lordDetails",id,"name")
        local changeValue = value - oldValue
        table.insert(self.m_dataTable,{name=name,value=value,change = changeValue})
    end    
    self.m_buffTableView:reloadData()
    self.oldSettingData = clone(newSettingData)
end

function KnightActMilitaryInfoView:buffCellSizeForTable(table, idx)
	return 640, 85
end

function KnightActMilitaryInfoView:buffTableCellAtIndex(table, idx)
	local real_idx = idx + 1
	if (real_idx > #self.m_dataTable) then
		return nil
	end

	local cell = table:dequeueCell()
	if (cell) then		
		cell:setData(real_idx, self.m_dataTable[real_idx], self)
	else
		cell = Drequire("game.knightActivity.teamBattle.KnightActMilitaryCell").new(real_idx, self.m_dataTable[real_idx], self)
	end
	return cell
end

function KnightActMilitaryInfoView:buffNumberOfCellsInTableView(table)
	return #self.m_dataTable
end


return KnightActMilitaryInfoView
