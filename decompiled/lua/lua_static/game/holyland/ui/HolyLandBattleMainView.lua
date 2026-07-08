

local HolyLandBattleMainView = class("HolyLandBattleMainView", PopupBaseView)
local ccud = cc.UserDefault:getInstance()


local HL_SanctuaryArmyController = require("game.holyland.ctrl.HLSanctuaryArmyController").getInstance()
function HolyLandBattleMainView:create(data)

	-- CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_map_face")
	-- CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_face")


    local view = HolyLandBattleMainView.new()
    Drequire("game.holyland.ui.HolyLandBattleMainView_ui"):create(view, 0)
	if view:initView(data) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function HolyLandBattleMainView:ctor()
  
 
end


--根据编队刷新UI
function HolyLandBattleMainView:updateArmysByIndex(index)
    local armyInfo = HolyLandController.getInstance():getSelfQueueByIndex(index)
    -- if not armyInfo then 
    --     return
    -- end 
    
    local dragonId = -1
    local heroId = -1
    local bookId = ""
    if armyInfo then
        dragonId = armyInfo.dragon and armyInfo.dragon.dragonId or -1
        heroId = armyInfo.general and armyInfo.general.generalId or -1
        bookId = armyInfo.tacticsBook and armyInfo.tacticsBook.tacticsBookId or ""
        self:setDragon(dragonId)
        self:setHero(heroId)
        self:setBattleBook(bookId)

        local soldiers = string.split(armyInfo.soldiers,"|")
        self.netArmys = {}
        for k,v in pairs(soldiers) do 
            local army = string.split(v,";")
            self.netArmys[army[1]] = tonumber(army[2])
        end 
    end
    self:sendGetPowerCmd()
    
end 
--miniMap
function HolyLandBattleMainView:initView(data)
    self.m_index = data
    self.m_curPowerArr = {}
    self.m_curPower = 0
    self.m_power = 0
    self.m_powerData = {}
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_quickBtn, _lang("105149"))     -- 快速选择
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_marchBtn, getLang("115035"))   -- 保存
    self.ui.m_dragonTxt:setString(getLang("151445"))    -- 龙
    self.ui.m_heroTxt:setString(getLang("108633"))      -- 英雄
    self.ui.txt_aormationName:setString(getLang("361001"))  -- 战技书

    self.m_teamHeroId = {}
    local selfQueues = HolyLandController.getInstance():getSelfQueueInfos()
    for k, v in pairs(selfQueues) do
        if v.general and v.general.generalId  then
           self.m_teamHeroId[v.index] = v.general.generalId
        end
    end

	local view_size = self:getContentSize()
    local bg_size   = self.ui.m_viewBg_bk:getContentSize()
    self.ui.m_viewBg_bk:setScaleX(view_size.width / bg_size.width)
    self.ui.m_viewBg_bk:setScaleY(view_size.height / bg_size.height)
    self.netArmys = {}
	self:intiSettingNode()
    self:initArmyTypeInfo()
    self:initArmyTableView()
    return true
end

function HolyLandBattleMainView:initArmyTableView()

	local list_size = self.ui.m_infoList:getContentSize()
	self.m_tabView = cc.TableView:create(list_size)
	self.m_tabView:setTag(1234)
	self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tabView:setDelegate()
	self.m_tabView:registerScriptHandler(function(table, idx)  return self:cellSizeForTable(table, idx)     end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tabView:registerScriptHandler(function(table)       return self:numberOfCellsInTableView(table)  end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tabView:registerScriptHandler(function(table, idx)  return self:tableCellAtIndex(table, idx)     end, cc.TABLECELL_SIZE_AT_INDEX)
	self.ui.m_infoList:addChild(self.m_tabView, 1)
    
	--self:updateInfo()
end

function HolyLandBattleMainView:updateInfo()
    self.m_tabView:reloadData()
end



function HolyLandBattleMainView:cellSizeForTable(table, idx)
    return 640, 122
end

function HolyLandBattleMainView:tableCellAtIndex(table, idx)
    if idx >= #self.m_tmpArray then
        return nil
    end
    
    local maxForceNum = self:getMaxSoilderNum()
    local cell = table:dequeueCell()
    if idx < #self.m_tmpArray then
        local gid = self.m_tmpArray[idx+1]
        local num = self:getArmysNumById(gid) ;
        local battleInfos = TroopsController:call("getInstance"):getProperty("m_tmpBattleInfos")
        if battleInfos[gid] ~= nil then
            num = battleInfos[gid]
        end

        if cell then
            cell:setData(gid, num, self.m_bType, self.m_rally, maxForceNum)
            cell:setTag(idx)
        else
            local fun = function(num,id)
                self:changePower(num,id)
            end
            cell = Drequire("game.holyland.ui.HolyLandSoldierCell"):create(self, gid, num, self.m_bType, self.m_rally, maxForceNum, self.m_diyRally, self.m_battlType,fun)
            cell:setTag(idx)
        end
    end
    return cell
end

function HolyLandBattleMainView:numberOfCellsInTableView(table)
    return #self.m_tmpArray
end
function HolyLandBattleMainView:getMaxSoilderNum()
    local count = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_army","k2"))
	return count
end 

function HolyLandBattleMainView:getSelectSoliderCount()
    local solider = 0
    self.m_selfectSolider = 0
    for key, value in pairs(self.m_tmpArray) do
   
        local gid = self.m_tmpArray[key]
        local num = self:getArmysNumById(gid) ;
        local battleInfos = TroopsController:call("getInstance"):getProperty("m_tmpBattleInfos")
        
      
        TroopsController:call("getInstance"):call("updateTmpBattleData", value, num, value, false)
        self.m_curPowerArr[gid] =  num
        solider = solider + num
        
    end
    local curLoadNum = TroopsController:call("getInstance"):getProperty("m_curLoadNum")
    if solider == 0 and math.floor(curLoadNum) ~= 0 then
        self:unselectAll()
    end
    self:updateSelectSolider(solider)
end

function HolyLandBattleMainView:updateSelectSolider(num)
    self.ui.m_msg1Label:setString(num)
    local maxNum = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_army","k2"))
    self.ui.m_msg3Label:setString("/"..maxNum)
    HolyLandController:getInstance():setSolider(num)
end

function HolyLandBattleMainView:changePower(num,id)
    local power = 0
    local solider = 0
        
    if table.isNilOrEmpty(self.m_curPowerArr) then
        self.m_curPowerArr[id] = num
    else
        self.m_curPowerArr[id] = num
    end
    
    for key, v in pairs(self.m_curPowerArr) do   
         local powerInfo = HolyLandController:getInstance():getConfigModel():getPowerById(key)
        if powerInfo then
            power = power + (tonumber(powerInfo.power) * v)
            solider = solider + v
        end
    end
    self.m_powerData.soilderPower = power
    power = self.m_power + power
    self:setPowerLab(power)
    
    self:updateSelectSolider(solider)
end

function HolyLandBattleMainView:refreshSoliderCount()
    self.ui.m_msg1Label:setString()
end

function HolyLandBattleMainView:generateData()
    TroopsController:call("getInstance"):setProperty("m_tmpFreeSoldiers", {})
    TroopsController:call("getInstance"):setProperty("m_tmpBattleInfos", {})
    TroopsController:call("getInstance"):setProperty("m_tmpConfSoldiers", {})
    self.m_tmpArray = {}
    local b_14_anyway = isFunOpenByKey("14army_attack_anyway")
    local b_angel_army = b_14_anyway == false and isFunOpenByKey("angel_army")
    local armyId_14 = {}
    if b_angel_army then
        local tempArmyId = self.m_angelArmyController:getSettingArmy(1)
        if not string.isNilOrEmpty(self.angelArmyId_format) then
            armyId_14[self.angelArmyId_format] = true
            if self.angelArmyId_format ~= tempArmyId then
                self.m_angelArmyController:setSettingArmy(1, self.angelArmyId_format)
            end
        else
            if not string.isNilOrEmpty(tempArmyId) then
                armyId_14[tempArmyId] = true
            end
        end
    end

    local b_night_army = b_14_anyway == false and isFunOpenByKey("night_army")
    if b_night_army then
        local tempArmyId = self.m_angelArmyController:getSettingArmyByGroup(1, SpecialArmyGroup.NIGHT_ARMY)
        if not string.isNilOrEmpty(self.nightArmyId_format) then
            armyId_14[self.nightArmyId_format] = true
            if self.nightArmyId_format ~= tempArmyId then
                self.m_angelArmyController:setSettingArmy(1, self.nightArmyId_format)
            end
        else
            if not string.isNilOrEmpty(tempArmyId) then
                armyId_14[tempArmyId] = true
            end
        end
    end

    local armyList = GlobalData:call("shared"):getProperty("armyList") 
    for key, value in pairs(armyList) do
        if value:getProperty("free") > 0 and value:getProperty("isArmy") and value:getProperty("armyLevel") >= self.m_lvSet - 1 then
            local isAdd14Army = true
            if b_angel_army or b_night_army then
                if value:getProperty("armyLevel") == 13 then
                    if not armyId_14[key] then
                        isAdd14Army = false
                    end
                end
            end
            
            if isAdd14Army then
                local tmpFreeSoldiers = TroopsController:call("getInstance"):getProperty("m_tmpFreeSoldiers")
                local tmpConfSoldiers = TroopsController:call("getInstance"):getProperty("m_tmpConfSoldiers")

                tmpFreeSoldiers[key] = value:getProperty("free")
                tmpConfSoldiers[key] = value:getProperty("free")

                TroopsController:call("getInstance"):setProperty("m_tmpFreeSoldiers", tmpFreeSoldiers)
                TroopsController:call("getInstance"):setProperty("m_tmpConfSoldiers", tmpConfSoldiers)

                local addFlag = false
                for tmp_index, tmp_value in ipairs(self.m_tmpArray) do
                    local armyId = tmp_value
                    local armyLevel = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms", armyId, "level"))
                    if armyLevel - 1 < value:getProperty("armyLevel") then
                        table.insert(self.m_tmpArray, tmp_index, key)  -- self.m_tmpArray:insertObject(CCString:create(key), index)
                        addFlag = true
                        break
                    end
                end

                if not addFlag then
                    table.insert(self.m_tmpArray, key)  -- self.m_tmpArray:addObject(CCString:create())
                end
            end
        end
    end
    self:getSelectSoliderCount()

     for index, value in ipairs(self.m_tmpArray or {}) do
        local gid = self.m_tmpArray[index]
        local num = self:getArmysNumById(gid) ;
        local battleInfos = TroopsController:call("getInstance"):getProperty("m_tmpBattleInfos")
        if battleInfos[gid] ~= nil then
            num = battleInfos[gid]
        end
        TroopsController:call("getInstance"):call("updateTmpBattleData", value, num, value, false)
    end
    
end
function HolyLandBattleMainView:quickSelect(rate)
    local totalFree = ArmyController:call("getTotalFree")
    local maxForceNum = self:getMaxSoilderNum()
    local rate = math.min(atoi(rate) / 100, maxForceNum / totalFree)

    for index, value in ipairs(self.m_tmpArray or {}) do
        local tmpCntNum = TroopsController:call("getInstance"):getProperty("m_tmpConfSoldiers")[value] or 0
        local sendNum = math.floor(tmpCntNum * rate)
        TroopsController:call("getInstance"):call("updateTmpBattleData", value, sendNum, value, false)
    end
    
    TroopsController:call("getInstance"):call("makeLoadNumAll")
    CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create("ED_quick"))
end



-- 按指定字段排序
function HolyLandBattleMainView:sortTmpArrayByLv()
    local compare = function (armgId1, armgId2)
        local lvRank1 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId1, "level_rank")) or 0
        local lvRank2 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId2, "level_rank")) or 0
        -- true代表升序 false降序
        if self.m_lvOrderSet then
            return lvRank1 < lvRank2
        else 
            return lvRank2 < lvRank1
        end
    end
    
    table.sort(self.m_tmpArray, compare)
end

function HolyLandBattleMainView:sortTmpArrayByType()
    local compare = function (armgId1, armgId2)
        local armRank1 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId1, "arms_rank")) or 0
        local armRank2 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId2, "arms_rank")) or 0
        if self.m_typeOrderSet then
            return armRank1 < armRank2
        else 
            return armRank2 < armRank1
        end
    end
    
    table.sort(self.m_tmpArray, compare)
end

function HolyLandBattleMainView:sortTmpArrayByNum()
    local compare = function (armgId1, armgId2)
        local armyList = GlobalData:call("shared"):getProperty("armyList")
        local armNum1 = armyList[armgId1]:getProperty("free")
        local armNum2 = armyList[armgId2]:getProperty("free")
        if self.m_numOrderSet then
            return armNum1 < armNum2
        else 
            return armNum2 < armNum1
        end
    end
    
    table.sort(self.m_tmpArray, compare)
end

function HolyLandBattleMainView:intiSettingNode()

	local receiver = {}
	-- CCSafeNotificationCenter:postNotification("msg_soilderSet_getData", receiverDict)
	require("game.setting.SoildersMarchSettingController").getInstance():addSetNodeForLua(receiver, true,"holy")
	self.m_marchSettingNode = receiver["node"]
	if self.m_marchSettingNode then
		local size = self.m_marchSettingNode:getContentSize();
		local listSize = self.ui.m_infoList:getContentSize();
		local height = listSize.height - size.height;
		local pos = cc.p(listSize.width/2 + self.ui.m_infoList:getPositionX(), height + self.ui.m_infoList:getPositionY() + 60)
		self.m_marchSettingNode:setPosition(pos)
		self.ui.m_infoList:getParent():addChild(self.m_marchSettingNode)
		self.ui.m_infoList:setContentSize(CCSize(listSize.width, height))
        self.ui.m_powerLab:setString("0")
	end

    local queueData = HolyLandController.getInstance():getSelfQueueByIndex(self.m_index)
    if queueData then
         self.ui.m_powerLab:setString("0")
    end

	self.m_lvSet = tonumber(receiver["lvSet"])
	self.m_soilder_perSet = tonumber(receiver["perSet"])    
	self.m_lvOrderSet = receiver["lvOrderSet"]
	self.m_typeOrderSet = receiver["typeOrderSet"]
	self.m_numOrderSet = receiver["numOrderSet"]

end 

function HolyLandBattleMainView:initArmyTypeInfo()
	self.m_armyTypeInfo = Drequire("game.CommonPopup.MarchArmyTypeInfo"):create();
    if self.m_armyTypeInfo then   
        if self.m_marchSettingNode then
            local posY = self.m_marchSettingNode:getPositionY()
            self.m_armyTypeInfo:setPosition(cc.p(320, posY - 30))
        else
            local listSize = self.ui.m_infoList:getContentSize();
            local height = listSize.height + 50
            self.m_armyTypeInfo:setPosition(cc.p(320, height + self.ui.m_infoList:getPositionY()))
        end        
        self.ui.m_infoList:getParent():addChild(self.m_armyTypeInfo)
    end    
end 
    
-- 删除龙
function HolyLandBattleMainView:onClickDelDragon(pSender, event)
    self:setDragon("")
    self:sendGetPowerCmd()
end

function HolyLandBattleMainView:refHero(heroId)
    self:setHero(heroId)
    self:sendGetPowerCmd()
end

function HolyLandBattleMainView:setHero(heroId)
    self.m_heroId = heroId
    self.m_teamHeroId[self.m_index] = heroId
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
        self.ui.m_heroSpr:setScale(0.75)
        local title = CCCommonUtilsForLua:getPropById(self.m_heroId, "title")
        title = _lang(title)
        self.ui.m_heroTxt:setString(title)
        self.ui.m_heroYesSpr:setVisible(true)
        self.ui.m_heroSprCover:setVisible(false)
    else
        self.ui.m_delHeroBtn:setVisible(false)
        local sprName = "icon_battle_head_hero.png"
        self.ui.m_heroSprCover:setVisible(true)
        local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
        self.ui.m_heroSpr:setSpriteFrame(pFrame)
        self.ui.m_heroTxt:setString(_lang("169041"))
        self.ui.m_heroYesSpr:setVisible(false)   
    end
end

function HolyLandBattleMainView:refDragon(dragonId)
    self:setDragon(dragonId)
    self:sendGetPowerCmd()
end

function HolyLandBattleMainView:setDragon(dragonId)
    self.m_dragonId = dragonId
    local dragonUuid = ""
    local dragonInfo = DragonController:call("getInstance"):call("getDragonInfoByDragonBaseId", dragonId)
    if dragonInfo ~= nil then
        local picName = dragonInfo:call("getHeadPic")
        local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
        self.ui.m_dragonSpr:setSpriteFrame(pFrame)
        self.ui.m_dragonSpr:setScale(0.8)
        self.ui.m_dragonTxt:setString(_lang(dragonInfo:call("getName")))
        self.ui.m_dragonYesSpr:setVisible(true)
        self.m_dragonPower = dragonInfo:call("getPower")
        self.ui.m_delDragonBtn:setVisible(true)
        self.ui.m_dragonSprCover:setVisible(false)
        dragonUuid = dragonInfo:call("getUuid")
    else
        local speName = "icon_battle_head_dragon.png"
        self.ui.m_dragonSprCover:setVisible(true)
        local pFrame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(speName)
        self.ui.m_dragonSpr:setSpriteFrame(pFrame)
        self.ui.m_dragonTxt:setString(_lang("169040"))
        self.ui.m_dragonYesSpr:setVisible(false)
        self.ui.m_dragonPower = 0
        self.ui.m_delDragonBtn:setVisible(false)
    end
   
end

function HolyLandBattleMainView:updateBuffIcon()
   
end
function HolyLandBattleMainView:onClickDelHero(pSender, event)
    if (not CCCommonUtilsForLua:isFunOpenByKey("general_battle")) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("169042"))
        return
    end

    if (FunBuildController:call("getMainCityLv") < GlobalData:call("shared"):getProperty("heroMarchMainCityLvLimit")) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang_1("169685", CC_ITOA(GlobalData:call("shared"):getProperty("heroMarchMainCityLvLimit"))))
        return
    end

    if(self.m_battlType == PveTrainingType.PveHeroTraining and CCCommonUtilsForLua:isFunOpenByKey("test_hero_switch")) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("4502038")) -- 提示
        return
    end

    self:setHero("")
    self:sendGetPowerCmd()
end

-- 删除阵法
function HolyLandBattleMainView:onClickDelBook(pSender, event)
    self.m_aormationId = ""
    self.battleBookUuid = ""
    self.ui.m_delBookBtn:setVisible(false)
    self.ui.txt_aormationName:setString(getLang('52512479'))
    -- self.m_aormationTxtNode:setVisible(false)
    self.ui.m_aormationSpr:setVisible(false)
    self.ui.m_aorSprCover:setVisible(true)
    self:updateBuffIcon()
    self:sendGetPowerCmd()
end

function HolyLandBattleMainView:soilderSetUpdate(ref)
    if (ref == nil) then
        return
    end

    local receiver = dictToLuaTable(ref)
    if (receiver == nil) then
        return
    end

    local cInt1 = tonumber(receiver["lvSet"])
    if cInt1 then
        self.m_lvSet = cInt1
        --self:unselectAll()
        --self:generateData()
        --self:onClickQuickBtn(nil, cc.CONTROL_EVENTTYPE_TOUCH_DOWN)
    end
    
    local cInt2 = tonumber(receiver["perSet"])
    if cInt2 then
        self.m_soilder_perSet = cInt2
    end
    
    local cBool1 = receiver["lvOrderSet"]
    if cBool1 ~= nil then
        self.m_lvOrderSet = cBool1
 --self:sendBiEventByFunctionKey("HolyLandBattleMainView", {tag = "clickSortByLevel",uid=PlayerInfoController:getUid(), time=getTimeStamp(), marchType = self.m_bType})
        self:sortTmpArrayByLv()
    end
    
    local cBool2 = receiver["typeOrderSet"]
    if cBool2 ~= nil then
        self.m_typeOrderSet = cBool2
       -- self:sendBiEventByFunctionKey("HolyLandBattleMainView", {tag = "clickSortBySoldierType",uid=PlayerInfoController:getUid(), time=getTimeStamp(), marchType = self.m_bType})
        self:sortTmpArrayByType()
    end
    
    local cBool3 = receiver["numOrderSet"]
    if cBool3 ~= nil then
        self.m_numOrderSet = cBool3
      --  self:sendBiEventByFunctionKey("HolyLandBattleMainView", {tag = "clickSortBySoldierNum",uid=PlayerInfoController:getUid(), time=getTimeStamp(), marchType = self.m_bType})
        self:sortTmpArrayByNum()
    end
    
    self.m_tabView:reloadData()
end
function HolyLandBattleMainView:onClickBtnBack()
  
	PopupViewController:call("removePopupView", self)
 
end
function HolyLandBattleMainView:onClickDragonBtn(pSender, event)
    local dragons = {}  --已经在编队中id 
	local view = Drequire("game.holyland.ui.HolyLandDragonSelectView"):create({selectedDragonId = self.m_dragonId ,dragons = dragons})
    PopupViewController:addPopupView(view)

    
end
function HolyLandBattleMainView:onClickHeroBtn()

	local general_battle = CCCommonUtilsForLua:isFunOpenByKey("general_battle")
    if (not general_battle) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("169042"))
        return
    end

    if (FunBuildController:call("getMainCityLv") < GlobalData:call("shared"):getProperty("heroMarchMainCityLvLimit")) then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang_1("169685", CC_ITOA(GlobalData:call("shared"):getProperty("heroMarchMainCityLvLimit"))))
        return
    end
	
    local selects = {}
	local view = Drequire("game.holyland.ui.HolyLandHeroSelectView"):create({selectId = self.m_heroId ,selects = selects ,teamHeroId = self.m_teamHeroId})
    PopupViewController:addPopupView(view)

end 


-- 阵法选择
function HolyLandBattleMainView:onClickAormation(pSender, event)
	local view = Drequire("game.holyland.ui.HolyLandBookSelectView"):create(self.battleBookUuid)
    PopupViewController:addPopupView(view)
end

function HolyLandBattleMainView:sendGetPowerCmd()
    local dragonUuid = ""
    if self.m_dragonId then
        local dragonInfo = DragonController:call("getInstance"):call("getDragonInfoByDragonBaseId", self.m_dragonId)
        if dragonInfo then
            dragonUuid = dragonInfo:call("getUuid")
        end
    end

    HL_SanctuaryArmyController:requsetPowerCmd(self.m_index,dragonUuid,self.m_heroId,0,self.battleBookUuid)
end

function HolyLandBattleMainView:refBattleBook(bookuuid)
    self:setBattleBook(bookuuid)
    self:sendGetPowerCmd()
end

function HolyLandBattleMainView:saveSuccess()
    self:call("closeSelf")
end

--设置战技书
function HolyLandBattleMainView:setBattleBook(bookuuid)
    self.battleBookUuid = bookuuid
    if (self.battleBookUuid == "") then
        self.ui.txt_aormationName:setString(getLang('52512479'))
        -- self.m_aormationTxtNode:setVisible(false)
        self.ui.m_aormationSpr:setVisible(false)
        self.ui.m_aorSprCover:setVisible(true)
        self.ui.m_delBookBtn:setVisible(false)
    else
        self.ui.m_delBookBtn:setVisible(true)
        self.ui.m_aorSprCover:setVisible(false)
        self.ui.m_aormationSpr:setVisible(true)
        -- self.m_aormationTxtNode:setVisible(true)
       
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("set_book_name_pic"), "action")
        dict:setObject(CCString:create(self.battleBookUuid), "battleBookUuid")
        dict:setObject(self.ui.m_aormationSpr, "bookSpr")
        dict:setObject(CCFloat:create(0.3),"iconScale")
        BattleBookCtl.getInstance():todoBattleBook(dict)
        self.ui.txt_aormationName:setString(dict:objectForKey("bookName"):getCString())
    end

    
end


function HolyLandBattleMainView:onClickQuickBtn(pSender, pCCControlEvent)
    if (#self.m_tmpArray == 0) then
        return
    end
    local curLoadNum = TroopsController:call("getInstance"):getProperty("m_curLoadNum")
    if(math.floor(curLoadNum) == 0) then
        self:selectAll()
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_quickBtn, _lang("105146"))
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_quickBtn, _lang("105149"))
        self:unselectAll()
        self:setPowerLab(self.m_power)
    end
    TroopsController:call("getInstance"):call("changeArrTime")
    local cell_count = self:numberOfCellsInTableView()
    for index = 1, cell_count do
        local cell = self.m_tabView:cellAtIndex(index-1)
        if cell then
            cell:refresh()
        end
    end
   
end

function HolyLandBattleMainView:setPowerLab(power)
    self.ui.m_powerLab:setString(CC_CMDITOA(power))
    local size = self.ui.m_powerLab:getContentSize()
    if size.width > 80 then
        local x = self.ui.m_powerLab:getPositionX() - size.width/2 - self.ui.m_powerIcon:getContentSize().width/4
        self.ui.m_powerIcon:setPositionX(x)
    end
end

function HolyLandBattleMainView:unselectAll()
    for index, value in ipairs(self.m_tmpArray) do
        local soldierId = value
        TroopsController:call("getInstance"):call("updateTmpBattleData", soldierId, 0, soldierId, false)
        self:changePower(0,soldierId)
    end
    TroopsController:call("getInstance"):call("makeLoadNumAll")
end

function HolyLandBattleMainView:selectAll(marchNum)
    local totalNum = 0
    local maxForceNum = self:getMaxSoilderNum()

    for index, value in ipairs(self.m_tmpArray) do
        local soldierId = tostring(value)
        TroopsController:call("getInstance"):call("updateTmpBattleData", soldierId, 0, soldierId, false);
    end
    for index, value in ipairs(self.m_tmpArray) do
        local soldierId = value
        local armType = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", soldierId, "arm"))
        local tmpCntNum = 0
        tmpCntNum = TroopsController:call("getInstance"):getProperty("m_tmpConfSoldiers")[soldierId] or 0
        tmpCntNum = totalNum + tmpCntNum >= maxForceNum and (maxForceNum - totalNum) or tmpCntNum
        TroopsController:call("getInstance"):call("updateTmpBattleData", soldierId, tmpCntNum, soldierId)
        
       
        totalNum = totalNum + tmpCntNum
        self:changePower(tmpCntNum,soldierId)
    end
    TroopsController:call("getInstance"):call("makeLoadNumAll")
end


function HolyLandBattleMainView:getArmysNumById(id)
   return  self.netArmys[id] or 0
end


function HolyLandBattleMainView:updateSanctuaryArmy()
    self:updateArmysByIndex(self.m_index)
    self:generateData()
    if self.m_armyTypeInfo then
        self.m_armyTypeInfo:refresh()
    end
    self:updateInfo()
end 

function HolyLandBattleMainView:onClickMarchBtn()
    if self.m_heroId == "" or  self.m_heroId == nil then
        CCCommonUtilsForLua:call("flyHint", "", "",getLang("53107888"))
        return
    end

    local soldierDict = dictToLuaTable(TroopsController:call("getInstance"):call("saveBattle"))
    local formatStr = ""
    local sumFormat = 0
    for key, value in pairs(soldierDict) do
        local id = CC_ITOA(key)
        local num = CC_ITOA(value)
        if formatStr == "" then
            formatStr = string.join(";", id, num)
        else
            formatStr = string.format("%s|%s;%s", formatStr, id, num)
        end

        sumFormat = sumFormat + atoi(key)
    end

    if string.isNilOrEmpty(formatStr) then
        CCCommonUtilsForLua:call("flyHint", "", "",getLang("53107915"))
        return
    end
    
    local dragonUuid = ""
    if self.m_dragonId then
        local dragonInfo = DragonController:call("getInstance"):call("getDragonInfoByDragonBaseId", self.m_dragonId)
        if dragonInfo then
            dragonUuid = dragonInfo:call("getUuid")
        end
    end

    local power = self.ui.m_powerLab:getString()
    local cleanStr = string.gsub(power, ",", "")
    -- 转换为数字
    local num = tonumber(cleanStr)
    HolyLandController.getInstance():getCmdManager():reqSaveQueue(self.m_index,dragonUuid,self.m_heroId,formatStr,self.battleBookUuid,tonumber(num))
   
end 

function HolyLandBattleMainView:updateLoadInfo(obj)
    if self.m_armyTypeInfo then
        self.m_armyTypeInfo:refresh()
    end
end

function HolyLandBattleMainView:onRefPower(param)
    local data = dictToLuaTable(param)
    local power = 0
    self.m_powerData = data
    if data.power then
        local str = self.ui.m_powerLab:getString()
        -- 移除所有逗号
        local cleanStr = string.gsub(str, ",", "")
        -- 转换为数字 （这里面包含了兵的战力 兵的战力是前端计算的 服务器不返回）
        local num = tonumber(cleanStr)
        
         for key, v in pairs(self.m_curPowerArr) do   
            local powerInfo = HolyLandController:getInstance():getConfigModel():getPowerById(key)
            if powerInfo then
                power = power + (tonumber(powerInfo.power) * v)
            end
        end
        self.m_power = data.power
    end

    if data.battleBookPower == 0 and data.generalPower == 0 and data.petDragonPower == 0 then
        self.ui.m_powerIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "icon_buduizhanli.png"))
    else
        self.ui.m_powerIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "shengyu_icon_zhanli.png"))
    end
    self.m_powerData.soilderPower = power
    power = self.m_power + power
    self:setPowerLab(power)
end

--刷新UI的方法
function HolyLandBattleMainView:onEnter()
    registerScriptObserver(self, self.soilderSetUpdate,MessageType.MSG_SOILDERSET_UPDATE)
    registerScriptObserver(self, self.onRefPower, "sanctuaryArmy.power")
    --gNotifierCenter:listen("holyLand_update_select", self.updateSlect, self)
   -- gNotifierCenter:listen("holyLand_sanctuaryArmy", self.updateSanctuaryArmy, self)
    
    gNotifierCenter:listen("msg_holyLand_selected_dragon", self.refDragon, self)
    gNotifierCenter:listen("msg_holyLand_selected_hero", self.refHero, self)
    gNotifierCenter:listen("msg_holyLand_selected_book", self.refBattleBook, self)
    gNotifierCenter:listen("sanctuaryArmy.save", self.saveSuccess, self)
    gNotifierCenter:ignore("sanctuaryArmy.basePower", self.onGetBasePower, self)

    registerScriptObserver(self, self.onGuidShowPower, "Msg_SanBattle_Power_Show")
    registerScriptObserver(self, self.onGuidCloseAllView, "Msg_SanBattle_Formation_Close")
    registerScriptObserver(self, self.onGuidHidePower, "Msg_SanBattle_Power_Hide")

    LuaScriptGuideController:getInstance():addUI("SanBattle_Formation_Close", self.ui.m_btnBack)
    registerScriptObserver(self, self.updateLoadInfo, MessageType.MSG_TROOPS_BATTLE_LOAD)
    self:updateSanctuaryArmy()
    --HL_SanctuaryArmyController:reqBasePower(self.m_index)
end 

function HolyLandBattleMainView:onExit()
    gNotifierCenter:ignore("sanctuaryArmy.basePower", self.onGetBasePower, self)
    unregisterScriptObserver(self, "sanctuaryArmy.power")
    unregisterScriptObserver(self, "Msg_SanBattle_Power_Show")
    unregisterScriptObserver(self, "Msg_SanBattle_Formation_Close")
    unregisterScriptObserver(self, "Msg_SanBattle_Power_Hide")
    unregisterScriptObserver(self, MessageType.MSG_SOILDERSET_UPDATE)
   -- gNotifierCenter:ignore("holyLand_update_select", self.updateSlect, self)
    --gNotifierCenter:ignore("holyLand_sanctuaryArmy", self.updateSanctuaryArmy, self)
    gNotifierCenter:ignore("msg_holyLand_selected_dragon", self.refDragon, self)
    gNotifierCenter:ignore("msg_holyLand_selected_hero", self.refHero, self)
    gNotifierCenter:ignore("msg_holyLand_selected_book", self.refBattleBook, self)
    gNotifierCenter:ignore("sanctuaryArmy.save", self.saveSuccess, self)
    unregisterScriptObserver(self, MessageType.MSG_TROOPS_BATTLE_LOAD)
end 

function HolyLandBattleMainView:onGetBasePower(data)
      local armyInfo = HolyLandController.getInstance():getSelfQueueByIndex(self.m_index)
    if not armyInfo then 
        local data = dictToLuaTable(param)
        local power = 0
        if data.power then
             self.ui.m_powerLab:setString(data.power)
        end
    end 

end

function HolyLandBattleMainView:onGuidShowPower()
    self.ui.m_guidePower:setVisible(true)
end


function HolyLandBattleMainView:onGuidHidePower()
     self.ui.m_guidePower:setVisible(false)
end

function HolyLandBattleMainView:onGuidCloseAllView()
     PopupViewController:call("removeAllPopupView")
end

function HolyLandBattleMainView:onHelpClick()
    local HolyLandBattlePowerDlg = Drequire("game.holyland.ui.HolyLandBattlePowerDlg")
    local view = HolyLandBattlePowerDlg:create(self.m_powerData)
    PopupViewController:call("addPopupView", view)
end

return HolyLandBattleMainView