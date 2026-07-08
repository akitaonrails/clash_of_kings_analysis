local ArtilleryProduceView = class("ArtilleryProduceView",
    function ()
        return ArcPopupBaseView:call("create", 2)
    end
)

local TYPE_ARTILLERY = 33 

local MAX_DAMAGE = 20
local MAX_VOLUME = 10
local MAX_SPEED = 100

local produceKey = "LastArtilleryProduceId" 

function ArtilleryProduceView:create(buildingKey)
    local view = ArtilleryProduceView.new()
    if view:initView(buildingKey) then 
        return view 
    end
end

function ArtilleryProduceView:initView(buildingKey)
    if FunOpenController:isUnlock("fun_444000Produce", true) == false then
        return false
    end
    local ccbUri = "produceArtilleryView.ccbi"
    local proxy = cc.CCBProxy:create()
    local node = CCBReaderLoad(ccbUri, proxy, self)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end

    node:registerScriptHandler(onNodeEvent)
    self:addChild(node) 


    --ArcPopupbaseView
    self:setHDPanelFlag(true)
    self:setIsHDPanel(true)
    self:setContentSize(getWinSize())
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 4, true)
    CCLoadSprite:call("loadDynamicResourceByName", "artillery_face")
    
    self:initUICreateObj() --初始化UI创建对象
    self:initCCBCreateObj() --初始化CCB创建对象
    self:resetByBuildingId(buildingKey) --根据BuildingId重置,这里m_buildingId其实构造时候已经赋值

    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        	-- return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

    self:initResist()

    return true    
end

function ArtilleryProduceView:initUICreateObj( ... )
    --初始化m_slider
    local sliderW = 280
    local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
    m_sliderBg:setInsetBottom(5)
    m_sliderBg:setInsetLeft(5)
    m_sliderBg:setInsetRight(5)
    m_sliderBg:setInsetTop(5)
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(sliderW/2, 25))
    m_sliderBg:setContentSize(CCSize(sliderW,18))

    local proSp = CCLoadSprite:call("createSprite","pro_soldier_jindutiao2.png")
    local thuSp = CCLoadSprite:call("createSprite","huadongtiao1.png")
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        thuSp:setScaleX(thuSp:getScaleX()*0.77)
    end
end

function ArtilleryProduceView:initCCBCreateObj( ... )
    self.m_numTxt:setString(getLang("104907", ""))
    if not CCCommonUtilsForLua:call("isFlip") then
        local txtSize = self.m_numTxt:getContentSize()
        local posX = self.m_numTxt:getPositionX()
        local scaleX = self.m_numTxt:getScaleX()
        self.m_numValueTxt:setPositionX(txtSize.width * scaleX + posX + 5)
    end

    local add = self:call("getExtendHeightWithoutTop")
    Dprint("getExtendHeightWithoutTop add", add)

    if not (CCCommonUtilsForLua:call("isIosAndroidPad")) then
        self.m_arcNode:setPosition(ccp(self.m_arcNode:getPositionX()-40, self.m_arcNode:getPositionY()+add/2))
        self.m_soldierNode:setPosition(ccp(self.m_soldierNode:getPositionX(), self.m_soldierNode:getPositionY()+add/2))
        self.m_nodeShortInfo:setPositionY(self.m_nodeShortInfo:getPositionY() + add/4)
    end

    self.m_cdBarNode:setVisible(false)

    --初始化各个条
    self.m_clipSpeed = self:setNodeClip(self.m_barHP, ccp(0, 0))
    self.m_clipVolume = self:setNodeClip(self.m_barDefence, ccp(0, 0))
    self.m_clipDamage = self:setNodeClip(self.m_barAttack, ccp(0, 0))

    --各项属性
    self.m_txtAttack:setString(getLang("9490008"))
    self.m_txtDefence:setString(getLang("9490009"))
    self.m_txtHP:setString(getLang("9490007"))
    self.m_txtCD:setString(getLang("9490010"))
end

function ArtilleryProduceView:resetByBuildingId(buildingKey)
    self:resetSomeUI()                  -- 重置部分UI
    self:initGameLogic(buildingKey)     -- 初始化游戏逻辑
    --self:initLayout()                   -- 初始化布局
    self:resetSomeCCBObjByBuildingId()  -- 根据m_buildingId重置局部CCB对象
end

function ArtilleryProduceView:resetSomeUI( ... )
    self:call("setModelLayerOpacity",0)
    if self.m_nodeBlack then
        self.m_nodeBlack:removeFromParent()
        self.m_nodeBlack = nil
    end

    if self.m_arcScroll then
        self.m_arcScroll:removeFromParent()
        self.m_arcScroll = nil
    end 

    if self.m_nodeBlack then
        self.m_nodeBlack:removeFromParent()
        self.m_nodeBlack = nil
    end
end

function ArtilleryProduceView:setNodeClip(pNode, pAnchor)
    local posX, posY = pNode:getPosition()
    local size = pNode:getContentSize()
    local pClipNode = CCClipNode:call("create", size.width, size.height)
    pNode:getParent():addChild(pClipNode)
    pClipNode:setAnchorPoint(pAnchor)
    pNode:retain()
    pNode:removeFromParent()
    pClipNode:addChild(pNode)
    pNode:setPosition(0, 0)
    pNode:release()
    pClipNode:setPosition(posX, posY)
    return pClipNode
end

function ArtilleryProduceView:initGameLogic(buildingKey)
    self.m_buildingKey = tonumber(buildingKey)
    self.m_guideKey = ""
   
    self.buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    self.artilleryManager = require("game.artillery.ArtilleryManager")


    self.m_buildingName = self.buildInfo:getProperty("name")
    self.m_buildingStarLv = self.buildInfo:getProperty("starNum")
    self.m_buildingUuid = self.buildInfo:getProperty("uuid")
    self.m_buildingLevel = self.buildInfo:getProperty("level") + self.m_buildingStarLv
    self.m_bPlayAniInfo = false
    self.m_bSoldiersInTouch = false


    self.m_pos = 1
    self.m_willNum = -1

    self.artilleries = self.artilleryManager.getArtilleries()
    dump(self.artilleries, "artilleries")

    local playerInfo = GlobalData:call("getPlayerInfo")
    local uid = playerInfo:getProperty("uid")
    local lastProduceId = CCUserDefault:sharedUserDefault():getStringForKey(uid .. produceKey, "")

    for index, artilleryId in ipairs(self.artilleries) do
        if lastProduceId == artilleryId then 
            self.m_pos = index
            break
        end

        local artilleryData = self.artilleryManager.getArtilleryData(artilleryId)
        if artilleryData.buildUnlock and artilleryData.techUnlock and artilleryData.sagaUnlock then
            if index > self.m_pos then 
                self.m_pos = index
            end
        end
    end

    self.artilleries = tableReverse(self.artilleries)
    self.m_pos = #self.artilleries - self.m_pos + 1

    self.artilleryId = self.artilleries[self.m_pos]
end

function ArtilleryProduceView:resetSomeCCBObjByBuildingId()
    -- self.m_btnTitle1:setString(getLang("102132"))
    self.m_trainBtn_Lab:setString(getLang("9490004"))

    --石台
    self.m_soldierBg:setVisible(true)
    self.m_makeResNode:setVisible(false)
    self.m_newIcon:setVisible(false)

    if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
        self.m_nodeDetail:setPositionY(self.m_soldierNode:getPositionY()+920)
        self.m_resSalesNode:setPositionY(self.m_nodeDetail:getPositionY()+80)
    else
        self.m_nodeDetail:setPositionY(self.m_soldierNode:getPositionY()+350)
        self.m_resSalesNode:setPositionY(self.m_nodeDetail:getPositionY()+50)
    end

    --训练士兵的剩余时间显示
    self.m_qid = QID_MAX
    self.m_cdBarNode:setVisible(false)
    self.m_bottomNode:setVisible(true)
    self.m_resNode:setVisible(true)

    local buildType = math.floor(self.m_buildingKey / 1000)
    local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", buildType)
    if (qType ~= -1) then
        self.m_qid = QueueController:call("getMinTimeQidByType", qType)
        if (self.m_qid ~= QID_MAX) then
            local allQueuesInfo = GlobalData:call("shared"):getProperty("allQueuesInfo")
            local qInfo = allQueuesInfo[self.m_qid]
            local itemId = QueueController:call("getItemId", qInfo:getProperty("key"))
            local name = CCCommonUtilsForLua:call("getNameById", tostring(itemId))
            self.m_nameText:setString(name)
            self.m_cdBtnTxt:setString(getLang("104903"))

            self.m_cdBarNode:setVisible(true)
            self.m_bottomNode:setVisible(false)
            self.m_resNode:setVisible(false)
        end
    end


    --设置好位置后再显示资源图标
    --self.m_makeResNode:setVisible(true)
    self.m_soldierIconNode:removeAllChildren()
end

function ArtilleryProduceView:changeTabInfo(tabIdx)
    local posX, posY = self["m_soilderTabNode"..tabIdx]:getPosition()
    self.m_soilderTabSprite:setPosition(posX, posY)

    local artilleryData = self.artilleryManager.getArtilleryData(self.artilleryId)
    if not artilleryData then return end 
    self.m_idx = tabIdx
    self.m_numValueTxt:setString(CC_CMDITOAL(artilleryData.num))
    self:refresh()
end

function ArtilleryProduceView:operateRes()
    self:operateResForObj()
    self.m_bGoOperateRes = true

end

function ArtilleryProduceView:operateResForObj()
    self:resetResNeedNode()
    self:refresh()
    
    if not self.m_bIsLoadResOk2 then
        --self:AsyLoadRes(nil)
        if self.m_arcScroll == nil then
            local m_arcArtilleries = CCArray:create() 
            local num = #self.artilleries         
            for i = 1, num do
                local artilleryId = self.artilleries[i]
                local aInfo = self.artilleryManager.getArtilleryData(artilleryId)
                local name = getLang(aInfo.name)
                local icon = aInfo.icon .. ".png"
                local isLocked = not (aInfo.buildUnlock and aInfo.techUnlock and aInfo.sagaUnlock)
                local info = ArcInfo:call("create", i - 1, name, icon, isLocked, 110, 204)
                m_arcArtilleries:addObject(info)
            end

            self.m_arcScroll = ArcScrollView:call("create", m_arcArtilleries, 2, self.m_pos-1, self.m_buildingStarLv)
            self.m_arcNode:addChild(tolua.cast(self.m_arcScroll, "cc.Node"))
        end

    end    
end

function ArtilleryProduceView:AsyLoadRes2(type)
    self.m_bIsLoadResOk2 = true
    if not self.m_bGoOperateRes then return end
    self:operateResForObj()
end

function ArtilleryProduceView:arcButtonClick(pObj)
    local index = pObj:valueForKey("index"):getCString()
    local currentIndex = atoi(index) + 1

    if #self.artilleries >= currentIndex then
        self.artilleryId = self.artilleries[currentIndex]
    end

    SoundController:call("playEffects", Music_Sfx_click_button)

    self:resetResNeedNode()
    self:refresh()
end

function ArtilleryProduceView:onEnter( ... )
    self.m_begArtilleryId = self.artilleryId
    self:update()
    self:schedule()
    self:initShortInfo()
    self:refresh()
    self:operateRes()

    UIComponent:call("showResourceBar", true)
    local function callback2(pObj) self:refresh(pObj) end
    local function callback3(pObj) self:refresh(pObj) end
    local function callback4(pObj) self:call("closeSelf") end
    local function callback5(pObj) self:arcButtonClick(pObj) end
    local function callback6(pObj) self:removeWaitInterface(pObj) end
    --local function callback7(pObj) self:immediatelyFinishFortHandle(pObj) end

    local handler2 = self:registerHandler(callback2)
    local handler3 = self:registerHandler(callback3)
    local handler4 = self:registerHandler(callback4)
    local handler5 = self:registerHandler(callback5)
    local handler6 = self:registerHandler(callback6)
    --local handler7 = self:registerHandler(callback7)

    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "artillery.damage")
    CCSafeNotificationCenter:registerScriptObserver(self, handler3, MSG_CITY_RESOURCES_UPDATE)
    CCSafeNotificationCenter:registerScriptObserver(self, handler4, "artillery.produce")
    CCSafeNotificationCenter:registerScriptObserver(self,handler5,"arcButtonClick_ON")
    CCSafeNotificationCenter:registerScriptObserver(self, handler6, "artillery.remove")
    --CCSafeNotificationCenter:registerScriptObserver(self,handler7,"train.fort.immediately")
end

function ArtilleryProduceView:onExit( ... )
    self.m_willNum = -1
    self:unschedule()
    self:StopPlayShortInfo()
    --CCSafeNotificationCenter:unregisterScriptObserver(self, "LuckdayActivityEffectNotify")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "artillery.damage")
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_CITY_RESOURCES_UPDATE)
    --CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_QUICK_TROOPS_HARVEST)
    CCSafeNotificationCenter:unregisterScriptObserver(self, "arcButtonClick_ON")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "artillery.produce")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "artillery.remove")
end

function ArtilleryProduceView:refresh()
    local artilleryData = self:getCurArtilleryData()
    self.m_soldierIconNode:removeAllChildren()
    self.m_particleNode:removeAllChildren()
    self.m_nodeShortInfo:setVisible(false)
    self.m_resNeedNode:setVisible(true)

    local occupyVolume = self.artilleryManager.getOccupyVolume()
    local allVolume = self.artilleryManager.getAllVolume()
    self.m_sales1Label:setString(getLang("9490006") .. CC_CMDITOAL(occupyVolume) .. "/" .. CC_CMDITOAL(allVolume))
    self.m_numValueTxt:setString(CC_CMDITOAL(artilleryData.num or 0))

    local damage = self.artilleryManager.getDamage()
    local damageLimit = self.artilleryManager.getDamageLimit()
    self.m_curLimitLabel:setString(getLang("9490005") .. " " .. CC_CMDITOAL(damage) .. "/" .. CC_CMDITOAL(damageLimit))

    self.m_txtAttackNum:setString(artilleryData.damage)
    self.m_txtDefenceNum:setString(artilleryData.volume)
    self.m_txtHPNum:setString(artilleryData.speed)
    self.m_txtCDNum:setString(format_time(atoi(artilleryData.CD_time)))

    if damageLimit ~= 0 then
        local scale = math.min(damage / damageLimit, 1)
        self.m_pSalesBar:setScaleX(scale)
    end

    if (artilleryData == nil) then
        self.m_makeResNode:setVisible(false)
        self.m_bottomNode:setVisible(false)
        self.m_numValueTxt:setString("0")
        return
    end

    self.m_nodeShortInfo:setVisible(true)
    self.m_fAniTick = WorldController:call("getTime") / 1000
    self.m_tipsNode0:setVisible(true)

    local description = CCCommonUtilsForLua:call("getPropById", self.artilleryId, "description")
    local tipStr = getLang(description)

    local label = CCLabelIF:call("create1", tipStr)
    label:call("setFontSize", 20)

    local size = label:call("getContentSize")
    local scaleX = label:call("getOriginScaleX")
    if (size.width * scaleX > 400) then
        local arr = CCArray:create()
        arr:addObject(CCString:create(tipStr))

        local rollText = RollingText:call("createForLua", arr, 400, 186, 155, 123)
        self.m_tipsNode:removeAllChildren()
        self.m_tipsNode:setPositionX(-200)
        self.m_tipsNode:addChild(tolua.cast(rollText, "cc.Node"))
    else
        label:call("setColor", cc.c3b(186, 155, 123))
        self.m_tipsNode:removeAllChildren()
        self.m_tipsNode:setPositionX(0)
        self.m_tipsNode:addChild(tolua.cast(label, "cc.Node"))
    end

    self.m_tipsNode:setVisible(true)

    self:addArtilleryIcon()
    self:checkSoliderIsLock()

    if self.artilleryLock then
        self.m_resNeedNode:setVisible(false)
        self.m_bottomNode:setVisible(false)
        self.m_numValueTxt:setString("0")
        self.m_lockTxt:setVisible(true)
        return
    end

    self.m_bottomNode:setVisible(true)
    self.m_sliderNode:setVisible(false) 
    self.m_lockTxt:setVisible(false)

    local time = self:getTrainTime(1)
    self.m_timeTxt:setString(format_time(time))

    self.m_resNeedMap = {}
    self.m_resNeedMap[WorldResourceType.Wood] = atoi(artilleryData.wood)
    self.m_resNeedMap[WorldResourceType.Stone] = atoi(artilleryData.stone)
    self.m_resNeedMap[WorldResourceType.Iron] = atoi(artilleryData.iron)
    self.m_resNeedMap[WorldResourceType.Food] = atoi(artilleryData.food)

    local needItemMap = self.artilleryManager.getNeedItemMap(self.artilleryId)
    for k,v in ipairs(needItemMap) do
        self.m_resNeedMap[atoi(v[1])] = atoi(v[2]) 
    end
    
    self.m_notEnoughRes = false

    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    for k, v in pairs(self.m_resNeedMap) do
        local resTotal = 0
        if k == WorldResourceType.Wood then
            resTotal = resourceInfo:call("totalWood")
        elseif k == WorldResourceType.Stone then
            resTotal = resourceInfo:call("totalStone")
        elseif k == WorldResourceType.Iron then
            resTotal = resourceInfo:call("totalIron")
        elseif k == WorldResourceType.Food then
            resTotal = resourceInfo:call("totalFood")
        else
            resTotal = ToolController:call("getToolInfoByIdForLua", k):call("getCNT")
        end

        if k < WorldResourceType.Gold and resTotal < self.m_resNeedMap[k] then
            self.m_notEnoughRes = true
        end

        local c_num = self.m_resNeedMap[k]

        if self.m_resCellMap == nil then self.m_resCellMap = {} end
        if self.m_resCellMap[k] == nil then
            local cellNode = Drequire("game.productionSoldier.ProductionResCellForLua").new():create(k)
            cellNode:setData(c_num, resTotal, 0)
            self.m_resCellMap[k] = cellNode
        else
            self.m_resCellMap[k]:setData(c_num, resTotal, 0)
        end
    end
        
    self:checkItemEnough()

    if (self.m_qid ~= QID_MAX) then
        self.m_cdBarNode:setVisible(true)
        self.m_bottomNode:setVisible(false)
        self.m_resNode:setVisible(false)
    end
end

function ArtilleryProduceView:resetResNeedNode( ... )
    local artilleryData = self:getCurArtilleryData()

    local cellTypeVec = {}
    cellTypeVec[#cellTypeVec+1] = WorldResourceType.Wood
    cellTypeVec[#cellTypeVec+1] = WorldResourceType.Food
    cellTypeVec[#cellTypeVec+1] = WorldResourceType.Iron
    cellTypeVec[#cellTypeVec+1] = WorldResourceType.Stone

    local needItemMap = self.artilleryManager.getNeedItemMap(self.artilleryId)
    for k,v in ipairs(needItemMap) do
        cellTypeVec[#cellTypeVec+1] = atoi(v[1])
    end

    if self.m_resCellMap == nil then self.m_resCellMap = {} end

    for k,v in pairs(self.m_resCellMap or {}) do
        self.m_resNeedNode:addChild(v)
        v:setVisible(false)
    end

    for k,v in pairs(cellTypeVec or {}) do
        if k > 4 then
            local cell = require("game.productionSoldier.ProductionResCellForLua").new():create(cellTypeVec[k])
            self.m_resCellMap[cellTypeVec[k]] = cell
            self.m_resNeedNode:addChild(cell) 
        end
    end
    local cellNumbers = #cellTypeVec

    local cellWidth = 150 
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        cellWidth = 340
    end
    for i= 1, cellNumbers do
        local idx = i
        if cellTypeVec[i] and self.m_resCellMap[cellTypeVec[i]] then
            if i > 4 then
                idx = i - 4
                self.m_resCellMap[cellTypeVec[i]]:setPosition(ccp(-(2.5 - idx)*cellWidth , -88))
                self.m_resCellMap[cellTypeVec[i]]:setVisible(true)
            else
                self.m_resCellMap[cellTypeVec[i]]:setPosition(ccp(-(2.5 - idx)*cellWidth, 0))
                self.m_resCellMap[cellTypeVec[i]]:setVisible(true)
            end
        end
    end
end

function ArtilleryProduceView:checkSoliderIsLock()
    local artilleryData = self:getCurArtilleryData()

    local lockTxt = ""
    if artilleryData.buildUnlock == false then
        local unlockLevel = atoi(artilleryData.build) - FUN_BUILD_ARTILLERY
        lockTxt = lockTxt .. getLang("9490016", getLang(self.m_buildingName), unlockLevel) .. "\n"
    end

    if artilleryData.techUnlock == false then
        local needLv = atoi(artilleryData.science) % 100
        local realScienceId = atoi(artilleryData.science) - needLv
        local name = CCCommonUtilsForLua:call("getPropByIdGroup", "science", tostring(realScienceId), "name")
        Dprint("techUnlock", name, realScienceId)
        lockTxt = lockTxt .. getLang("9490017", getLang(name)) .. "\n"
    end

    if artilleryData.sagaUnlock == false then
        local science_id = CCCommonUtilsForLua:call("getPropByIdGroup", "saga_tower_science_up", artilleryData.saga_science, "science_id")
        Dprint("artilleryData.saga_science", artilleryData.saga_science, science_id)
        local highTechData = HighTechController.getInstance():getScienceDataById(atoi(science_id))
        if highTechData then
            local name = highTechData:getName()
            Dprint("sagaUnlock", name)
            lockTxt = lockTxt .. getLang("9490018", getLang(name))
        end
    end

    if lockTxt ~= "" then
        self.artilleryLock = true
        self.m_lockTxt:setString(lockTxt)
    else
        self.artilleryLock = false
    end
end

function ArtilleryProduceView:addArtilleryIcon()
    local artilleryData = self:getCurArtilleryData()
    local icon = (artilleryData.icon or "") .. ".png"
    local pic = CCLoadSprite:call("createSprite",icon)
    pic:setPosition(ccp(0,172))
    self.m_soldierIconNode:addChild(pic)
end

function ArtilleryProduceView:onTrainBtnClick()
    -- body
    Dprint("ArtilleryProduceView:onTrainBtnClick")

    if not self:checkVolume() then
        YesNoDialog:call("show", getLang("9490036"))
        return 
    end

    if self.m_notEnoughRes then
        local trainMax = self:getTrainMax()
        local num = 1
        if (num > trainMax) then num = trainMax end

        local artilleryData = self:getCurArtilleryData()
        local pro = 1.0
        local woodNum = atoi(artilleryData.wood) * num * pro
        local foodNum = atoi(artilleryData.food) * num * pro
        local silverNum = atoi(artilleryData.silver) * num * pro
        local stoneNum = atoi(artilleryData.stone) * num * pro
        local ironNum = atoi(artilleryData.iron) * num * pro

        local needWood = 0
        local needFood = 0
        local needSilver = 0
        local needStone = 0
        local needIron = 0
        local useGold = 0

        local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
        local totalWood = resourceInfo:call("totalWood")
        local totalStone = resourceInfo:call("totalStone")
        local totalIron = resourceInfo:call("totalIron")
        local totalFood = resourceInfo:call("totalFood")

        if (woodNum > totalWood) then
            needWood = woodNum - totalWood
            useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Wood, needWood)
        end

        if (stoneNum > totalStone) then
            needStone = stoneNum - totalStone
            useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Stone, needStone)
        end

        if (ironNum > totalIron) then
            needIron = ironNum - totalIron
            useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Iron, needIron)
        end

        if (foodNum > totalFood) then
            needFood = foodNum - totalFood
            useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Food, needFood)
        end

        local function confirm() self:produce() end
        local handler = self:registerHandler(confirm) 
        local view = ConfirmDialogView:call("createForLua", needFood, needWood, needIron, needStone, needSilver, useGold, handler, getLang("9490061"), getLang("9490004"))
        PopupViewController:call("addPopupView", view)
    else
        self:produce()
    end
end

function ArtilleryProduceView:onClearCDClick()
    -- body
    Dprint("ArtilleryProduceView:onClearCDClick")

    if (self.m_tmpGold > 0) then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local gold = playerInfo:getProperty("gold")
        if (gold < self.m_tmpGold) then
            YesNoDialog:call("gotoPayTips")
            return
        end
    end

    QueueController:call("startCCDQueue", self.m_qid, "", false, self.m_tmpGold, "", 2)
    PopupViewController:call("removeAllPopupView")
end

function ArtilleryProduceView:checkItemEnough()
    local enough = true
    local needItemMap = self.artilleryManager.getNeedItemMap(self.artilleryId)
    for k,v in ipairs(needItemMap) do
        local itemId = atoi(v[1])
        local needNum = atoi(v[2])
        local toolInfo = ToolController:call("getToolInfoByIdForLua", itemId)
        local ownNum = toolInfo:call("getCNT")
        Dprint("ownNum, needNum", ownNum, needNum)
        if ownNum < needNum then
            enough = false
            break
        end
    end

    self.m_trainBtn:setEnabled(enough)
end

function ArtilleryProduceView:checkVolume()
    local occupyVolume = self.artilleryManager.getOccupyVolume()
    local allVolume = self.artilleryManager.getAllVolume()
    local artilleryData = self:getCurArtilleryData()
    return (allVolume - occupyVolume) >= atoi(artilleryData.volume)
end

function ArtilleryProduceView:getCurArtilleryData()
    return self.artilleryManager.getArtilleryData(self.artilleryId)
end

function ArtilleryProduceView:getTrainMax()
    return self.artilleryManager.getArtilleryTrainMax()
end

function ArtilleryProduceView:produce()
    local artilleryData = self:getCurArtilleryData()
    local trainMax = self:getTrainMax()
    local num =1
    if (num == 0) then return end
    if (num > trainMax) then num = trainMax end

    local pro = 1.0

    local woodNum = atoi(artilleryData.wood) * num * pro
    local foodNum = atoi(artilleryData.food) * num * pro
    local silverNum = atoi(artilleryData.silver) * num * pro
    local stoneNum = atoi(artilleryData.stone) * num * pro
    local ironNum = atoi(artilleryData.iron) * num * pro

    local needWood = 0
    local needFood = 0
    local needSilver = 0
    local needStone = 0
    local needIron = 0
    local useGold = 0

    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    local totalWood = resourceInfo:call("totalWood")
    local totalStone = resourceInfo:call("totalStone")
    local totalIron = resourceInfo:call("totalIron")
    local totalFood = resourceInfo:call("totalFood")

    if (woodNum > totalWood) then
        needWood = woodNum - totalWood
        useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Wood, needWood)
    end

    if (stoneNum > totalStone) then
        needStone = stoneNum - totalStone
        useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Stone, needStone)
    end

    if (ironNum > totalIron) then
        needIron = ironNum - totalIron
        useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Iron, needIron)
    end

    if (foodNum > totalFood) then
        needFood = foodNum - totalFood
        useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Food, needFood)
    end

    local playerInfo = GlobalData:call("getPlayerInfo")
    local uid = playerInfo:getProperty("uid")
    CCUserDefault:sharedUserDefault():setStringForKey(uid .. produceKey, self.artilleryId)
    CCUserDefault:sharedUserDefault():flush()

    local gold = playerInfo:getProperty("gold")
    if (gold < useGold and useGold > 0) then
        YesNoDialog:call("showYesDialog", getLang("E100001"))
        return
    end

    self.artilleryManager.produce(self.artilleryId, num, useGold > 0 and true or false)
    self.m_waitInterface = GameController:call("showWaitInterface1", self.m_trainBtn)
    SoundController:call("playEffects", Music_Sfx_city_train)
end

function ArtilleryProduceView:getTrainTime(num)
    -- body
    return self.artilleryManager.getArtilleryTrainTime(self.artilleryId, num)
end

function ArtilleryProduceView:removeWaitInterface()
    if self.m_waitInterface then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
end

function ArtilleryProduceView:initShortInfo(  )
    for i = 1, #self.artilleries do
        local artilleryId = self.artilleries[i]
        local artilleryData = self.artilleryManager.getArtilleryData(artilleryId)
        
        local damage = atoi(artilleryData.damage)
        local volume = atoi(artilleryData.volume)
        local speed = atoi(artilleryData.speed)

        if damage > MAX_DAMAGE then MAX_DAMAGE = damage end
        if volume > MAX_VOLUME then MAX_VOLUME = volume end
        if speed > MAX_SPEED then MAX_SPEED = speed end
    end

    self.m_barAttackBack:setPosition(self.m_clipDamage:getPosition())
    self.m_barDefenceBack:setPosition(self.m_clipVolume:getPosition())
    self.m_barHPBack:setPosition(self.m_clipSpeed:getPosition())

    self:setCurBarProgress()
end

function ArtilleryProduceView:setCurBarProgress()
    local artilleryData = self:getCurArtilleryData()
    if artilleryData == nil then return end
    self:setBarProgress(1, atoi(artilleryData.damage), MAX_DAMAGE)
    self:setBarProgress(2, atoi(artilleryData.volume), MAX_VOLUME)
    self:setBarProgress(3, atoi(artilleryData.speed), MAX_SPEED)
end

function ArtilleryProduceView:setBarProgress(proType, value, max)
    local size = self.m_nodeProgress:getContentSize()

    local pro = value / max
    pro = pro > 1 and 1 or pro
    pro = pro < 0 and 0 or pro

    local iWidth = math.floor(pro * size.width)

    local bar
    local barBack

    if (proType == 1) then
        bar = self.m_clipDamage
        barBack = self.m_barAttackBack
    elseif (proType == 2) then
        bar = self.m_clipVolume
        barBack = self.m_barDefenceBack
    elseif (proType == 3) then
        bar = self.m_clipSpeed
        barBack = self.m_barHPBack
    end
    local s2 = cc.size(iWidth, size.height)

    --背板缩放绘制
    if (barBack) then
        barBack:setPreferredSize(s2)
    end

    --前景裁剪
    if (bar) then
        s2.width = s2.width - 3
        bar:setContentSize(s2)
    end
end

function ArtilleryProduceView:setAniBarProgress(proType, dt, iBeg, iEnd, iMax)
    local dMax = 0.5
    local fCur = 0.0

    if (dt < dMax) then
        fCur = iBeg + (iEnd - iBeg) * (dt / dMax)
    else
        fCur = iEnd
    end

    self:setBarProgress(proType, fCur, iMax)
end

function ArtilleryProduceView:CheckForPlay()
    if (self.m_begArtilleryId == self.artilleryId) then return end

    --如果玩家拖动的话，就延迟0.5秒播放，防止他想看从1段到10段的差距
    --如果玩家松开的话，那么就立即播放当前的
    local fWait = 0.5
    if (self.m_bSoldiersInTouch) then
     local d = os.time() - self.m_fAniTick - fWait
     if d < 0 then return end
    end

    self:StartPlayShortInfo()
end

function ArtilleryProduceView:StartPlayShortInfo()
    --如果现在已经在播放状态了，那么就直接设置到目标
    --如果现在没在播放，加一个播放目标
    if self.m_bPlayAniInfo then return end

    if self.playEntry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.playEntry)
        self.playEntry = nil
    end

    local function update(dt) self:PlayShortInfo(dt) end
    self.playEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0, false)
    self.m_bPlayAniInfo = true
    self.m_fAniTick = WorldController:call("getTime") / 1000
end

function ArtilleryProduceView:StopPlayShortInfo()
    -- body
    if self.playEntry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.playEntry)
        self.playEntry = nil
    end
    self.m_bPlayAniInfo = false
    self.m_begArtilleryId = self.artilleryId
    self:setCurBarProgress()
end

function ArtilleryProduceView:PlayShortInfo(dt)
    local d = WorldController:call("getTime") / 1000 - self.m_fAniTick
    if (d > 0.5) then
        self:StopPlayShortInfo()
    else
        self:SetAniBarProgress(d)
    end
end

function ArtilleryProduceView:SetAniBarProgress(dt)
    Dprint("SetAniBarProgress", dt)
    local aiBeg = self.artilleryManager.getArtilleryData(self.m_begArtilleryId)
    local aiEnd = self.artilleryManager.getArtilleryData(self.artilleryId)

    self:setAniBarProgress(1, dt, atoi(aiBeg.damage), atoi(aiEnd.damage), MAX_DAMAGE)
    self:setAniBarProgress(2, dt, atoi(aiBeg.volume), atoi(aiEnd.volume), MAX_VOLUME)
    self:setAniBarProgress(3, dt, atoi(aiBeg.speed), atoi(aiEnd.speed), MAX_SPEED)
end

function ArtilleryProduceView:updateResist()
    local statusMap = GlobalData:call("shared"):getProperty("statusMap")
    local endTime = atoi(statusMap[22610041])
    local nowTime = GlobalData:call("getWorldTime")
    local remain = endTime - nowTime
    remain = remain > 0 and remain or 0

    --22610041新加的24小时的炮火抵抗
    if remain <= 0 then 
        endTime = atoi(statusMap[510783])
        remain = endTime - nowTime
        remain = remain > 0 and remain or 0
    end

    if remain > 0 then
        CCCommonUtilsForLua:call("setSpriteHGray", self.m_resistSp, false)
        CCCommonUtilsForLua:call("setSpriteHGray", self.m_resistSp1, false)
    else
        CCCommonUtilsForLua:call("setSpriteHGray", self.m_resistSp, true)
        CCCommonUtilsForLua:call("setSpriteHGray", self.m_resistSp1, true)
    end
    self.m_resistTime:setString(format_time(remain))
end

function ArtilleryProduceView:update(dt)
    self:updateResist()

    self.m_qid = QueueController:call("getMinTimeQidByType", TYPE_ARTILLERY)
    if self.m_qid == QID_MAX then return end

    local allQueuesInfo = GlobalData:call("shared"):getProperty("allQueuesInfo")
    local qInfo = allQueuesInfo[self.m_qid]
    local curTime = GlobalData:call("shared"):call("getWorldTime")
    local startTime = qInfo:getProperty("startTime")
    if (startTime == 0) then qInfo:setProperty("startTime", curTime) end

    local finishTime = qInfo:getProperty("finishTime")
    local sumTime = finishTime - startTime
    local tcurTime = finishTime - curTime
    local totalTime = qInfo:getProperty("totalTime")--bug fix:进度条和主城界面看到的进度条应该保持一致
    tcurTime = math.max(0, tcurTime)
    sumTime = math.max(1, sumTime)

    if (finishTime <= 0) then
        tcurTime = 0
        sumTime = 1
    end

    local _qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", math.floor(self.m_buildingKey / 1000))
    self.m_tmpGold = CCCommonUtilsForLua:call("getGoldByTime", tcurTime, _qType)
    self.m_cdGoldTxt:setString(CC_ITOA(self.m_tmpGold))

    local pro = tcurTime/totalTime
    pro = pro > 1 and 1 or pro
    self.m_timeText:setString(CC_SECTOA(tcurTime))

    local totalW = 342
    local w = (1-pro) * totalW
    local height = self.m_progrossBar:getContentSize().height
    --self.m_barClipNode:setContentSize(cc.size(w, height))

    if tcurTime <= 0 then
        self.m_qid = QID_MAX
        self.m_cdBarNode:setVisible(false)
        self.m_bottomNode:setVisible(true)
        self.m_resNode:setVisible(true)
        self.m_resNeedNode:setVisible(true)
        PopupViewController:call("removeAllPopupView")
    end 
end

function ArtilleryProduceView:schedule()
    -- body
    local function updatefunc1(dt) self:update(dt) end 
    self.entry1 = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc1, 1.0, false)

    local function updatefunc2(dt) self:CheckForPlay(dt) end 
    self.entry2 = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc2, 0.0, false)
end

function ArtilleryProduceView:unschedule()
    if self.entry1 then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
    end

    if self.entry2 then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry2)
        self.entry2 = nil
    end
end

function ArtilleryProduceView:onTouchBegan(x, y)
    if self.m_resistNode:isVisible() then
        self.m_resistNode:setVisible(false)
        return false
    end
    
    if isTouchInside(self.m_resistSp, x, y) then
        self.m_resistNode:setVisible(true)
        return true
    end
end

function ArtilleryProduceView:onTouchEnded(x, y)

end

function ArtilleryProduceView:initResist()
    self.m_resistTitle:setString(getLang("52044963"))
    self.m_resistDesc1:setString(getLang("52044964"))
    self.m_resistDesc2:setString(getLang("52044965"))

    local size1 = self.m_resistDesc1:getContentSize()
    local size2 = self.m_resistDesc2:getContentSize()

    local extra1 = size1.height - 38
    extra1 = extra1 > 0 and extra1 or 0
    local extra2 = size2.height - 38
    extra2 = extra2 > 0 and extra2 or 0 

    if extra1 > 0 then
        local originY = self.m_resistDesc2:getPositionY()
        self.m_resistDesc2:setPositionY(originY - extra1)
    end

    local bgSize = self.m_resistBg:getContentSize()
    self.m_resistBg:setContentSize(cc.size(bgSize.width, bgSize.height + extra1 + extra2))
end

function ArtilleryProduceView:onInfoBtnClick()
    local artilleryData = self:getCurArtilleryData()
    dump(artilleryData, "onInfoBtnClick")
    local numVec  = splitString(artilleryData.desc2_num, ";")
    YesNoDialog:show(getLang(artilleryData.desc2, numVec[1], numVec[2], numVec[3], numVec[4], numVec[5]))
end

function ArtilleryProduceView:onTipBtnClick()
    FaqHelper:call("showSingleFAQ", "45290")
    -- SceneController:call("playGuideVideo")
end

return ArtilleryProduceView