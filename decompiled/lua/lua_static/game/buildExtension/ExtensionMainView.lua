--@Description: 建筑扩建主界面
--@Author: HanXiaoQiang
--@Date: 2019-07-15 11:12:35

local ExtensionMainView = class("ExtensionMainView",function ( )
	return ArcPopupBaseView:call("create",7)
end)

--扩建部位位置图
local ExtensionBuildModel = Drequire("game.buildExtension.ExtensionBuildModel")
--选择扩建的部件
local ExtensionPartNode = Drequire("game.buildExtension.ExtensionPartNode")
--扩建部位位置
local partNodePosTbl = {
    [1] = {ccp(0,0)}
    ,[2] = {ccp(-90,0),ccp(90,0)}
    ,[3] = {ccp(-180,0),ccp(0,0),ccp(180,0)}
}
local EXTENSION_GOODS_ID = 36000116 --扩建消耗物品
local RENOVATION_GOODS_ID = 36000117 --改造消耗物品
local quality2Dialog = {
    "194005",--残破
    "194006",--简陋
    "194007",--普通
    "194008",--高级
    "194009",--精良
    "194010"--完美
}

function ExtensionMainView:create(buildKey)
    local view = ExtensionMainView.new()
    Drequire("game.buildExtension.ExtensionMainView_ui"):create(view)
    if view:initView(buildKey) then
        return view
    end
end

function ExtensionMainView:initView(buildKey)  
    self.buildKey = tostring(buildKey)   
    -- dump(self.buildKey,"hxq self.buildKey is ")    
    self.buildInfo = FunBuildController:call("getFunbuildForLua", tonumber(self.buildKey))
    if not self.buildInfo then
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("164114"))
        return false
    end
    CCLoadSprite:call("loadDynamicResourceByName", "buildExtension_face")
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.ui.touchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.touchLayer:setTouchEnabled(true)
    self.ui.touchLayer:setSwallowsTouches(false)
    self:setTouchEnabled(false)

    --initVisible
    self.ui.m_progressNode:setVisible(false)
    self.ui.m_limitRootNode:setVisible(true)
    self.ui.m_goldSpeedNode:setVisible(false)
    self.ui.m_itemSpeedUpNode:setVisible(false)
    self.ui.m_goldBuildNode:setVisible(true)
    self.ui.m_normalBuildNode:setVisible(true)
    self.ui.m_extraNode:setVisible(false)
    self.ui.m_extraShowNode:setVisible(false)

    --尺寸调整
    local realSize = cc.Director:getInstance():getIFWinSize()
    local SPRBG = self:getChildByTag(87)
    local nodeSize = self.ui.m_limitListNode:getContentSize()
    local _addH = (realSize.height - 852)/2
    if CCCommonUtilsForLua:isIosAndroidPad() then
        _addH = (realSize.height - 852*2.4)/2
    end   
    self.ui.m_limitNodeBG:setContentSize(cc.size(nodeSize.width,nodeSize.height + _addH))
    self.ui.m_limitTbl:setViewSize(cc.size(nodeSize.width,nodeSize.height + _addH))
    self.ui.m_limitTbl:setPositionY(self.ui.m_limitTbl:getPositionY() - _addH)
    self.ui.m_progressNode:setPositionY(self.ui.m_progressNode:getPositionY() - _addH)
    self.ui.m_reformNode:setPositionY(self.ui.m_reformNode:getPositionY() - _addH)

    if _addH > 60 then
        self.ui.m_renovationProNode:setPositionY(self.ui.m_renovationProNode:getPositionY() + _addH - 20)
        self.ui.m_resourceNode1:setPositionY(self.ui.m_resourceNode1:getPositionY() + 50)    
        self.ui.m_resourceNode2:setPositionY(self.ui.m_resourceNode2:getPositionY() + 20) 
        self.ui.m_resourceNode3:setPositionY(self.ui.m_resourceNode3:getPositionY() + 20)     
    end
    self.ui.m_reformNode:setVisible(false)

    self.ui.m_rebuildProNode:setVisible(false)

    self.ui.m_showPropTipNode:setVisible(false)
    
    --默认符合条件,不限制
    self.lock = false
    --向服务器请求该建筑的扩建信息 
    -- dump(self.buildInfo:getProperty("uuid"),"hxq self.buildInfo:getProperty(uuid) is")
    self.buildUuid = self.buildInfo:getProperty("uuid")
    self.buildLevel = self.buildInfo:getProperty("level")
    DataController.ExtensionDataController:reqBuildInfoByUuid(self.buildUuid)
    self.renovationType = {}
    self.showAni = 0
    self:createParticle("gloryProgress",2)
    self.ui.m_lvLabel:setString(getLang("194002",self.buildLevel))
    self.ui.m_nameLabel:setString(getLang(self.buildInfo:getProperty("name")))
    local information = CCCommonUtilsForLua:getPropById(tostring(math.floor(self.buildKey/1000)), "expansion_information")
    self.ui.m_infoBtn:setVisible(information and information ~= "")

    if CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainAuct_face") then
        self.ui.m_marqJump:setString(getLang("9461404"))
        if self:timeNotOpen() then 
            self.ui.m_btnJump:setVisible(false)
            self.ui.m_marqJump:setVisible(false)
        else
            self.ui.m_btnJump:setVisible(true)
            self.ui.m_marqJump:setVisible(true)
        end
    end

    return true
end

function ExtensionMainView:onInfoBtnClick()
    local view = BuildMoreInfoView:call("create", atoi(self.buildKey), true)
    PopupViewController:call("addPopupView", view)
end

function ExtensionMainView:onEnter()    
    self:updateResInfo()
    self:refreshView()
    CCSafeNotificationCenter:call("postNotification", "msg_main_scence_savePos") 
    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
    if layer then
        layer:call("onMoveToBuildAndOpen", tonumber(self.buildKey),9,0.25,false,false,true) 
    end

    registerScriptObserver(self,self.refreshView,"msg.ExtensionMainView.refreshView")
    registerScriptObserver(self,self.refreshTypeInfo,"msg.ExtensionMainView.refreshTypeInfo")

    local function callback1(pObj) self:updateResInfo(pObj) end
	local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, MSG_CITY_RESOURCES_UPDATE)
    registerScriptObserver(self,self.showCritAni,"msg.ExtensionMainView.crit")
    registerScriptObserver(self,self.showFlyHint,"msg.ExtensionMainView.flyHint")
    registerScriptObserver(self,self.updateResInfo,MSG_REFREASH_TOOL_DATA)
    registerScriptObserver(self,self.useMultySpeedFunBack,"useMultySpeed_Extension")    
end

function ExtensionMainView:onExit()
    unregisterScriptObserver(self,"msg.ExtensionMainView.refreshView")
    unregisterScriptObserver(self,"msg.ExtensionMainView.refreshTypeInfo")
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_CITY_RESOURCES_UPDATE)
    unregisterScriptObserver(self,"msg.ExtensionMainView.crit")
    unregisterScriptObserver(self,"msg.ExtensionMainView.flyHint")
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
    unregisterScriptObserver(self, "useMultySpeed_Extension")
    CCSafeNotificationCenter:call("postNotification", "msg_main_scence_goback")    
end

function ExtensionMainView:useMultySpeedFunBack(Ref)
	local tbl = dictToLuaTable(Ref)
	if nil ~= tbl and tbl.multySpeedType then
		local multySpeedType = tbl.multySpeedType
        if tonumber(multySpeedType) == 1 then
            local build_type = DataController.ExtensionDataController:checkBuildingType(self.buildKey)
            local tempGoodsStr = ""
            if tbl.tempGoodsStr then
                tempGoodsStr = tbl.tempGoodsStr
			end
			DataController.ExtensionDataController:goodsSpeedUpExtension(self.buildUuid,build_type,tempGoodsStr)
        end
    end    

end

function ExtensionMainView:updateTime(dt)
    local now = getTimeStamp()
    local lessTime = self.completeTime - now + 2
    local totalTime = self.completeTime - self.startTime
    if lessTime >= 0 then
        self.ui.m_processBar:setScaleX(1-(lessTime/totalTime))
        self.ui.m_labelTime:setString(CC_SECTOA(lessTime))
        local gold = CCCommonUtilsForLua:call('getGoldByTime', lessTime)
        self.ui.m_goldSpeedLabel:setString(CC_CMDITOA(gold))
        if GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") < tonumber(gold) then
            self.ui.m_goldSpeedBtn:setEnabled(false) 
        else
            self.ui.m_goldSpeedBtn:setEnabled(true)        
        end
    else
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            --请求数据
            DataController.ExtensionDataController:reqBuildInfoByUuid(self.buildUuid,self.buildKey)
            self.entry = nil
        end        
    end
end

--资源更新
function ExtensionMainView:updateResInfo(pObj)
	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local totalFood = resourceInfo:call("totalFood")
 	self.ui.m_wood:setString(CC_ITOA_K(totalWood))
 	self.ui.m_food:setString(CC_ITOA_K(totalFood))
 	self.ui.m_iron:setString(CC_ITOA_K(totalIron))
    self.ui.m_stone:setString(CC_ITOA_K(totalStone))
    if self.selectType then
        self:refreshTypeInfo(CCString:create(self.selectType))
    end
    local toolInfo = ToolController:call("getToolInfoByIdForLua", EXTENSION_GOODS_ID)
    if toolInfo then        
        local num = toolInfo:call("getCNT")
        self.ui.m_speGoods1:setString(CC_ITOA_K(num))
    end
    toolInfo = ToolController:call("getToolInfoByIdForLua", RENOVATION_GOODS_ID)
    if toolInfo then
        local num = toolInfo:call("getCNT")
        self.ui.m_speGoods2:setString(CC_ITOA_K(num))
    end
end
--触摸事件处理资源点击跳转
function ExtensionMainView:onTouchBegan(x,y)
    self.resourceType = -1
    if isTouchInside(self.ui.m_woodBarNode,x,y) then
        self.resourceType = 0
    elseif isTouchInside(self.ui.m_foodBarNode,x,y) then
        self.resourceType = 3
    elseif isTouchInside(self.ui.m_ironBarNode,x,y) then
        self.resourceType = 2
    elseif isTouchInside(self.ui.m_stoneBarNode,x,y) then
        self.resourceType = 1
    elseif isTouchInside(self.ui.m_speBarNode1,x,y) then
        self.resourceType = 5
    elseif isTouchInside(self.ui.m_speBarNode2,x,y) then
        self.resourceType = 6
    end
    if isTouchInside(self.ui.m_extraTouchNode,x,y) then
        self.ui.m_extraShowNode:setVisible(true)
    end
    if isTouchInside(self.ui.m_showPropTipSpr,x,y) then
        self.ui.m_showPropTipNode:setVisible(true)
    end
    self.touchBegan = true
    return true
end
function ExtensionMainView:onTouchMoved(x,y)
end
function ExtensionMainView:onTouchEnded(x,y)
    if not self.touchBegan then return end
    self.touchBegan = false
    self.ui.m_extraShowNode:setVisible(false)
    self.ui.m_showPropTipNode:setVisible(false)
    if self.resourceType > -1 and self.resourceType < 5 then
        local view = require("game.CommonPopup.UseResToolView"):create(self.resourceType)
        PopupViewController:addPopupInView(view)
    end
    if self.resourceType == 5 or self.resourceType == 6 then
        local needItemId = self.resourceType == 5 and EXTENSION_GOODS_ID or RENOVATION_GOODS_ID
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(needItemId))
        if view then
            PopupViewController:call("addPopupView", view)
        end
    end
end

function ExtensionMainView:adjustModelOrder(index)
    for i=1, 3 do
        local part = self.ui.m_modelNode:getChildByTag(i) 
        if part then       
            if i ~= index then
                part:setZOrder(1)
            else 
                part:setZOrder(2)
            end
        end
    end
end

--刷新界面布局
function ExtensionMainView:refreshView()
    self.ui.m_partListNode:removeAllChildren()    
    local tbl = DataController.ExtensionDataController:getBuildExtensionInfo(self.buildKey)
    -- dump(tbl,"hxq tbl is ")
    if not tbl then
        self.showAni = 1
        return
    end
    local index = 0
    --加载上方部件
    if self.showAni <= 1 then
        self.ui.m_modelNode:removeAllChildren()      
        for _,partInfo in pairs(tbl) do
            local buildModel = ExtensionBuildModel:create(partInfo,self)
            buildModel:setTag(tonumber(partInfo.type))
            self.ui.m_modelNode:addChild(buildModel)
        end
        self.showAni = self.showAni + 1
    end

    local build_type = DataController.ExtensionDataController:checkBuildingType(self.buildKey)
    if build_type then
        --扩建部件正在升级中
        local info = DataController.ExtensionDataController:getExtensionInfoByIdType(self.buildKey,build_type)
        self:updatePropInfo(info)
        local node = ExtensionPartNode:create(info)
        node:setTag(index)        
        self.ui.m_partListNode:addChild(node)
        self:updateButtonStateByType(2)
        self.startTime = tonumber(info:getProperty("startTime"))/1000 or 0
        self.completeTime = tonumber(info:getProperty("completeTime"))/1000 or 0
        self.ui.m_itemSpeedBtn:setEnabled(true)        
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end      
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))        
        self:updateTime()
    else
        --扩建界面
        for k,v in pairs(tbl or {}) do
            local node = ExtensionPartNode:create(v)
            index = index + 1            
            node:setTag(index)
            self.ui.m_partListNode:addChild(node)
            if self.selectType == nil then
                self.selectType = v:getProperty("type") 
            end
        end
        self:updateButtonStateByType(1)
        if self.selectType then
            self:refreshTypeInfo(CCString:create(self.selectType))
        end
    end        
    --调整位置
    local posTbl = partNodePosTbl[index]
    for i=1,index do        
        local partNode = self.ui.m_partListNode:getChildByTag(i)
        if partNode then
            partNode:setPosition(posTbl[i])
        end
    end
    if true then --DataController.ExtensionDataController:isBuildExtraPropActivity(self.buildKey,2) 隐藏属性常显示 
        self.ui.m_extraNode:setVisible(true)
        local buffStr,need_stage = DataController.ExtensionDataController:getExtraBuffStrByKey(self.buildKey)
        self.ui.m_extraPropLabel:setString(buffStr)
        local name = DataController.ExtensionDataController:getExtraPropByIdAndKey(self.buildKey,"name")
        self.ui.m_extraPropName:setString(getLang(name))
        if need_stage then
            local count = 1 --最多显示3条部件名称
            for k,extensionInfo in pairs(tbl) do
                if count > 3 then
                    break
                end
                local needQuality = quality2Dialog[math.min(need_stage,6)]
                local name = extensionInfo:getProperty("name")
                self.ui["m_extraPartTxt"..count]:setString(getLang(needQuality)..getLang(name).."(MAX)")                
                count = count + 1
            end
        end
        self.ui.m_extraNodeIcon:removeAllChildren()
        local iconName = DataController.ExtensionDataController:getExtraPropByIdAndKey(self.buildKey,"icon")
        local state = DataController.ExtensionDataController:isBuildExtraPropActivity(self.buildKey,1)
        if iconName and iconName ~= "" then
            iconName = iconName..".png"
            local sf = CCLoadSprite:call("getSF",iconName)
            if nil == sf then
                iconName = "hammer1.png"
            end
            local pic = CCLoadSprite:createSprite(iconName)
            CCCommonUtilsForLua:setSpriteMaxSize(pic, 70, true)            
            CCCommonUtilsForLua:call("setSpriteGray", pic, not state)
            self.ui.m_extraNodeIcon:addChild(pic)
        end
    else
        self.ui.m_extraNode:setVisible(false)
    end
    self:setPropTipsNodeInfo()
end

--更新按钮Node显示 type:1
function ExtensionMainView:updateButtonStateByType(type)
    if type == 1 then
        self.ui.m_progressNode:setVisible(false)
        self.ui.m_limitRootNode:setVisible(true)
        self.ui.m_goldSpeedNode:setVisible(false)
        self.ui.m_itemSpeedUpNode:setVisible(false)
        self.ui.m_goldBuildNode:setVisible(true)
        self.ui.m_normalBuildNode:setVisible(true)

    elseif type == 2 then
        self.ui.m_progressNode:setVisible(true)
        self.ui.m_limitRootNode:setVisible(false)
        self.ui.m_goldSpeedNode:setVisible(true)
        self.ui.m_itemSpeedUpNode:setVisible(true)
        self.ui.m_goldBuildNode:setVisible(false)
        self.ui.m_normalBuildNode:setVisible(false)
    end
end

--更新改造重置按钮
function ExtensionMainView:updateResetBtn()
    if CCCommonUtilsForLua:isFunOpenByKey("building_renovation_reset") == false then return end
    local info = DataController.ExtensionDataController:getExtensionInfoByIdType(self.buildKey,self.selectType)
    if not info then return end
    if info:isRenovationState() then
        local stage = atoi(info:getRenovationProp("stage"))
        local process = atoi(info:getRenovationProp("process"))
        if stage == 1 and process == 0 then
            self.ui.m_resetBtn:setVisible(false)
        else
            self.ui.m_resetBtn:setVisible(true)
        end
    else
        self.ui.m_resetBtn:setVisible(false)
    end
end

--刷新属性、消耗显示信息
function ExtensionMainView:refreshTypeInfo(ref)
    self.lock = false
    local build_type = DataController.ExtensionDataController:checkBuildingType(self.buildKey)
    if build_type or nil == ref then
        return
    end
    local type = ref:getCString()
    CCSafeNotificationCenter:postNotification("msg.ExtensionPartNode.resetSelectState",CCString:create(type))   
    self.selectType = type
    local info = DataController.ExtensionDataController:getExtensionInfoByIdType(self.buildKey,type)
    if not info:isRenovationState() then        
        self:updatePropInfo(info)
        self:updateCondictions(info)
        self.ui.m_reformNode:setVisible(false)
        self.ui.m_extensionLimitNode:setVisible(true)
        self.ui.m_btnNode:setVisible(true)
    else
        self:updatePropInfo(info)
        self.ui.m_btnNode:setVisible(false)
        self.ui.m_extensionLimitNode:setVisible(false)
        self.ui.m_reformNode:setVisible(true)
        self:updateRenovationProgress(info)
        self:updateRenovationCost(info)        
    end
end

--刷新升级条件
function ExtensionMainView:updateCondictions(info)
    if not info then
        return
    end
    local isMax = info:isMaxLevel()
    local costInfo = info:getCondictionInfo()
    local costTbl = {}        
    --2 建筑等级要求
    if costInfo.requireLevel then
        local value = self.buildLevel >= costInfo.requireLevel and true or false            
        local pic = self.buildInfo:getProperty("pic").."_"..CC_ITOA(GlobalData:call("shared"):getProperty("contryResType"))..".png"
        local name = self.buildInfo:getProperty("name")
        table.insert( costTbl, {type=2,itemId=self.buildKey,cost=0,level_condiction=value,pic = pic,name = name,level = costInfo.requireLevel,parent=self})
    end

    --3 其他部件正在升级
    local build_type = DataController.ExtensionDataController:checkBuildingType(self.buildKey)
    if build_type and build_type ~= type then
        -- table.insert( costTbl, {type=3,itemId=build_type,cost=0,parent=self})
    end
    --英雄技能扩建作用号数据
    local expansionEffect = nil
    if CCCommonUtilsForLua:isFunOpenByKey("extension_hero_skill_effect") then
        expansionEffect = info.data and info.data.expansionEffect and info.data.expansionEffect[1]
    end
     
    
    --1 物品
    if costInfo.goods then
       local blackFixed = nil
       if expansionEffect and expansionEffect.blackFixed and expansionEffect.blackRate then
          blackFixed = {fix = expansionEffect.blackFixed,rate = expansionEffect.blackRate,fixNext = expansionEffect.nextBlackFixed,rateNext = expansionEffect.nextBlackRate}
       end
        for k,v in pairs(costInfo.goods) do
            
            table.insert( costTbl, {type=1,itemId=k,cost=v,parent=self,effect = blackFixed})
        end            
    end
    --0 资源
    if costInfo.food then
        local foodFixed 
        if expansionEffect and expansionEffect.foodFixed and expansionEffect.foodRate then
            foodFixed = {fix = expansionEffect.foodFixed,rate = expansionEffect.foodRate,fixNext = expansionEffect.nextFoodFixed,rateNext = expansionEffect.nextFoodRate}
        end
        local itemId = WorldResourceType.Food
        table.insert( costTbl, {type=0,itemId=itemId,cost=costInfo.food,parent=self,effect = foodFixed})
       
    end
    if costInfo.wood then
        local woodFixed 
        if expansionEffect and expansionEffect.woodFixed and expansionEffect.woodRate then
            woodFixed = {fix = expansionEffect.woodFixed,rate = expansionEffect.woodRate,fixNext = expansionEffect.nextWoodFixed,rateNext = expansionEffect.nextWoodRate}
        end
        local itemId = WorldResourceType.Wood
        table.insert( costTbl, {type=0,itemId=itemId,cost=costInfo.wood,parent=self,effect = woodFixed})
    end
    if costInfo.stone then
        local stoneFixed 
        if expansionEffect and expansionEffect.stoneFixed and expansionEffect.stoneRate then
            stoneFixed = {fix = expansionEffect.stoneFixed,rate = expansionEffect.stoneRate,fixNext = expansionEffect.nextStoneFixed,rateNext = expansionEffect.nextStoneRate}
        end
        local itemId = WorldResourceType.Stone
        table.insert( costTbl, {type=0,itemId=itemId,cost=costInfo.stone,parent=self,effect = stoneFixed})
    end
    if costInfo.iron then
        local ironFixed 
        if expansionEffect and expansionEffect.ironFixed and expansionEffect.ironRate then
            ironFixed = {fix = expansionEffect.ironFixed,rate = expansionEffect.ironRate,fixNext = expansionEffect.nextIronFixed,rateNext = expansionEffect.nextIronRate}
        end
        local itemId = WorldResourceType.Iron
        table.insert( costTbl, {type=0,itemId=itemId,cost=costInfo.iron,parent=self,effect = ironFixed})
    end
    self.ui:setTableViewDataSource("m_limitTbl",costTbl)
    local function delayCall()
        local needTime = tonumber(info:getProperty("needTime")) or 0
        if needTime >= 0 then
            self.ui.m_timeLabel:setString(CC_SECTOA(needTime))
            local gold = CCCommonUtilsForLua:call('getGoldByTime', needTime)
            self.ui.m_inBtnGoldNum:setString(CC_CMDITOA(gold)) 
            if GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") < tonumber(gold) then
                self.ui.m_inBtnGoldNum:setColor(cc.c3b(222,22,22))
            else
                self.ui.m_inBtnGoldNum:setColor(cc.c3b(255,225,22))
            end
            if self.lock or isMax then
                self.ui.m_instantBtn:setEnabled(false)
                self.ui.m_buildBtn:setEnabled(false)
            else
                self.ui.m_instantBtn:setEnabled(true)
                self.ui.m_buildBtn:setEnabled(true)
            end
        end
    end
    runTimeDelayFunc(self,delayCall,0.2)
end

--更新属性显示
function ExtensionMainView:updatePropInfo(info)
    if not info then
        return
    end
    local nextStr = ""
    local dialog = ""
    local value = ""
    local level = tonumber(info:getProperty("level"))
    local titleTxt = getLang("102176")..": "..(level+1)
    if info:isMaxLevel() then
        titleTxt = getLang("115348",level)
    end
    local showPer = ""
    if not info:isRenovationState() then
        dialog = info:getProperty("Dialog")
        value = tonumber(info:getProperty("values")) or 0
        showPer = info:getProperty("values_type") == "1" 
        if level == 0 then
            value = 0
        end
        local nextValue = info:getNextLvValue()               
        if nextValue == "max" then
            nextStr = getLang("350279")
        else
            local add_value = tonumber(nextValue) - value
            nextStr = showPer and string.format( "+%.2f%%",add_value) or string.format( "+%d",add_value)
        end
    else
        dialog = info:getRenovationProp("Dialog")
        local eff = info:getRenovationProp("effect")  
        showPer = info:getRenovationProp("values_type") == "1"   
        for k,v in pairs(eff or {}) do
            value = v
            break
        end
        local stage = tonumber(info:getRenovationProp("stage"))
        titleTxt = getLang(quality2Dialog[math.min(stage,6)])
        nextStr = "MAX("..info:getRenovationProp("max")..")"
    end
    value = showPer and string.format( "%.2f%%",value ) or string.format( "%d",value )
    self.ui.m_propName:setString(getLang(dialog))
    self.ui.m_curValue:setString(value)
    self.ui.m_nextLabel:setString(titleTxt) 

    local x = self.ui.m_curValue:getPositionX()
    local width = self.ui.m_curValue:getContentSize().width
    self.ui.m_nextValue:setPositionX(x + width + 10)
    self.ui.m_nextValue:setString(nextStr)
    self:updateResetBtn()
end

--更新改造中的进度条显示
function ExtensionMainView:updateRenovationProgress(info)
    if not info then
        return
    end
    local renovationInfo = info.renovationInfo
    local process = tonumber(info:getRenovationProp("process")) or 0
    local process_max = tonumber(info:getRenovationProp("process_max")) or 100
    self.ui.m_progressNum:setString(process.."/"..process_max)

    self.ui.m_rebuildProNode:setVisible(true)
    for i=0,5 do
        local bgPro = self.ui.m_rebuildProNode:getChildByTag(i)
        bgPro:setVisible(false)
    end

    local color = tonumber(info:getRenovationProp("stage")) or 1    
    local sprBar = self.ui.m_rebuildProNode:getChildByTag(math.min(color-1,5))    
    sprBar:setVisible(true)
    sprBar:stopAllActions()
    local scaleNum = process/process_max
    local scale_to = cc.EaseSineIn:create(cc.ScaleTo:create(0.45,scaleNum,1)) 
    sprBar:runAction(cc.Sequence:create(scale_to))
    
    self.ui.node_particleProgress:stopAllActions()
    local startPosX = sprBar:getContentSize().width * sprBar:getScaleX() - 200   
    local endPosX = sprBar:getContentSize().width * scaleNum - 200
    self.ui.node_particleProgress:setPositionX(startPosX)
    local par_move = cc.MoveTo:create(0.45,ccp(endPosX,0))
    self.ui.node_particleProgress:runAction(par_move)     
end

--更新改造需要的资源消耗
function ExtensionMainView:updateRenovationCost(info)
    if not info then
        return
    end
    -- local multiple = info:getRenovationProp("crit_value")
    local critNum = info:getRenovationProp("crit_prob")
    local txt = getLang("4510102")..critNum.."%"
    self.ui.m_critRateLabel:setString(txt)
    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    local stage = tonumber(info:getRenovationProp("stage"))
    local process = tonumber(info:getRenovationProp("process"))
    local max_process = tonumber(info:getRenovationProp("process_max"))
    local checkBeMAX = false
    --判断是否已达最大改造等级
    if stage == 6 and process == max_process then
        checkBeMAX = true
        self.ui.m_progressNum:setString("max")
        self.ui.m_reformBtnNode:setVisible(false)
        self.ui.m_critRateLabel:setVisible(false)
        return
    else
        self.ui.m_reformBtnNode:setVisible(true)
        self.ui.m_critRateLabel:setVisible(true)
    end

    --检查资源
    local function checkResourceOK(type,num)
        local totalNum = 0  
        if type == WorldResourceType.Wood then     
            totalNum = resourceInfo:call("totalWood")
        elseif type == WorldResourceType.Stone then
            totalNum = resourceInfo:call("totalStone")
        elseif type == WorldResourceType.Iron then
            totalNum = resourceInfo:call("totalIron")
        elseif type == WorldResourceType.Food then
            totalNum = resourceInfo:call("totalFood")
        end
        return num <= totalNum
    end

    local costInfo = info:getRenovationCost()
    local resourceCost = costInfo.resource
    local goodsCost = costInfo.goods
    local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(goodsCost[1]))
    local goodsOK = toolInfo:call("getCNT") >= goodsCost[2]
    for i=1,3 do
        self.ui["m_costResLabel"..i]:setColor(cc.c3b(222,222,222))
        self.ui["m_goodsLabel"..i]:setColor(cc.c3b(222,222,222))        
        local res = resourceCost[i]
        self.renovationType[i] = res.type
        self.ui["m_costResLabel"..i]:setString(CC_ITOA_K(res.num))
        self.ui["m_goodsLabel"..i]:setString(CC_ITOA_K(goodsCost[2]))
        self.ui["m_resourceIcon"..i]:removeAllChildren()
        local pic = CCCommonUtilsForLua:call("getResourceIconByType", res.type)
        local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 40, true)
        self.ui["m_resourceIcon"..i]:addChild(icon)
        self.ui["m_goodsIconNode"..i]:removeAllChildren()
        local iconName = CCCommonUtilsForLua:call("getIcon", tostring(goodsCost[1]))
        local icon = CCLoadSprite:call("createSprite", iconName, CCLoadSpriteType.CCLoadSpriteType_GOODS)
        CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 30, true)
        self.ui["m_goodsIconNode"..i]:addChild(icon)

        if goodsOK and checkResourceOK(res.type,res.num) then
            self.ui["m_resBtn"..i]:setEnabled(true)
        else
            self.ui["m_resBtn"..i]:setEnabled(false)
            if not goodsOK then
                self.ui["m_goodsLabel"..i]:setColor(cc.c3b(222,20,20))
            else--资源不足
                self.ui["m_costResLabel"..i]:setColor(cc.c3b(222,20,20))
            end            
        end
        local btnTitle = ""
        if res.type == WorldResourceType.Wood then
            btnTitle = getLang("194014")
        elseif res.type == WorldResourceType.Stone then
            btnTitle = getLang("194013")
        elseif res.type == WorldResourceType.Iron then
            btnTitle = getLang("194018")
        elseif res.type == WorldResourceType.Food then
            btnTitle = getLang("194015")
        end
        self.ui["m_btnLabel"..i]:setString(btnTitle)
    end
end

--金币秒
function ExtensionMainView:onInstantClick( )    
    local info = DataController.ExtensionDataController:getExtensionInfoByIdType(self.buildKey,self.selectType)
    local needTime = tonumber(info:getProperty("needTime")) or 0
    local gold = CCCommonUtilsForLua:call('getGoldByTime', needTime)
    if GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") < tonumber(gold) then
        YesNoDialog:call("gotoPayTips")
		return        
    end
    self.ui.m_instantBtn:setEnabled(false)
    if self.selectType and not self.lock then
        DataController.ExtensionDataController:reqLevelUpByUuidAndType(self.buildUuid,self.selectType,2)
    end 
end
--扩建
function ExtensionMainView:onCreateOrUpClick( )
    if self.selectType and not self.lock then
        DataController.ExtensionDataController:reqLevelUpByUuidAndType(self.buildUuid,self.selectType,1)
    end
    self.ui.m_buildBtn:setEnabled(false)
end

--道具加速界面(扩建中)
function ExtensionMainView:onClickSpeedUp()
    local build_type = DataController.ExtensionDataController:checkBuildingType(self.buildKey)
    if build_type then
        local view = Drequire("game.buildExtension.ExtensionSpeedUpView"):create(build_type,self.buildUuid,self.startTime,self.completeTime)
        if view then
            PopupViewController:addPopupInView(view)
        end
        -- local multySpeedType = 11
        -- local time = tonumber(self.completeTime)-getTimeStamp()
        -- local view = Drequire("game.CommonPopup.UseMultySpeedView"):create(tostring(multySpeedType), tostring(time))
        -- if view then
        --     PopupViewController:addPopupView(view)
        -- end
    end
end

--金币加速(扩建中)
function ExtensionMainView:onClickGoldSpeed()
    local build_type = DataController.ExtensionDataController:checkBuildingType(self.buildKey)
    if build_type then
        DataController.ExtensionDataController:goldSpeedUpExtension(self.buildUuid,build_type)
    end
    self.ui.m_goldSpeedBtn:setEnabled(false)
end

function ExtensionMainView:onClickResBtn1()    
    DataController.ExtensionDataController:reqExtensionRenovation(self.buildUuid,self.selectType,self.renovationType[1])
    self.onClickNode = self.ui["m_resourceNode1"]
    self.ui["m_resBtn1"]:setEnabled(false)
end

function ExtensionMainView:onClickResBtn2()    
    DataController.ExtensionDataController:reqExtensionRenovation(self.buildUuid,self.selectType,self.renovationType[2])
    self.onClickNode = self.ui["m_resourceNode2"]
    self.ui["m_resBtn2"]:setEnabled(false)
end

function ExtensionMainView:onClickResBtn3()    
    DataController.ExtensionDataController:reqExtensionRenovation(self.buildUuid,self.selectType,self.renovationType[3])
    self.onClickNode = self.ui["m_resourceNode3"]
    self.ui["m_resBtn3"]:setEnabled(false)
end

function ExtensionMainView:onClickReset()
    local function confirm()
        Dprint("self.buildUuid,self.selectType", self.buildUuid,self.selectType)
        DataController.ExtensionDataController:doRenovationReset(self.buildUuid,self.selectType)
    end
    YesNoDialog:show(getLang("195033"), confirm)
end

--显示暴击效果
function ExtensionMainView:showCritAni(ref)
    if not ref then
        return
    end
    self.ui.m_critLabel:stopAllActions()
    local multiple = ref:getCString()
    self.ui.m_critLabel:setString("X"..multiple)
    local scale_to = cc.EaseBackIn:create(cc.ScaleTo:create(0.56,1.5,1.5))
    local fade_in = cc.FadeIn:create(0.01)
    local fade_out = cc.FadeOut:create(0.4)   
    local call_back = cc.CallFunc:create(function()
        self.ui.m_mainNode:stopAllActions()
        local s_scale_to = cc.ScaleTo:create(0.2,1.06,1.06)
        local s_scale_back = cc.ScaleTo:create(0.1,1,1)
        self.ui.m_mainNode:runAction(cc.Sequence:create(s_scale_to,s_scale_back))
    end)
    self.ui.m_critLabel:runAction(cc.Sequence:create(fade_in,call_back,scale_to,fade_out))
end

--显示改造后数值浮动
function ExtensionMainView:showFlyHint(ref)
    if not ref then
        return
    end
    local num = ref:getValue()
    if num > 0 then
        self.ui.m_flyLabel:setString("+"..num)
        self.ui.m_flyLabel:setColor(cc.c3b(10,190,50))
    else
        self.ui.m_flyLabel:setString(num)
        self.ui.m_flyLabel:setColor(cc.c3b(255,35,35))
    end
    if self.onClickNode then
        self.ui.m_flyLabel:stopAllActions()
        local start_pos = ccp(self.onClickNode:getPositionX(),self.onClickNode:getPositionY()+40)
        local end_pos = ccp(start_pos.x,start_pos.y+30)
        self.ui.m_flyLabel:setPosition(start_pos)
        local move_to = cc.EaseSineIn:create(cc.MoveTo:create(0.55,end_pos))
        local fade_in = cc.FadeIn:create(0.01)
        local fade_out = cc.FadeOut:create(0.85)
        local scale_to = cc.ScaleTo:create(0.65,1.4,1.4)
        local scale_back = cc.ScaleTo:create(0.30,1,1)
        local spwan = cc.Spawn:create(move_to,cc.Sequence:create(scale_to,scale_back))
        local seq = cc.Sequence:create(fade_in,spwan,fade_out)
        self.ui.m_flyLabel:runAction(seq)
    end
end
--创建特效
function ExtensionMainView:createParticle(name , tag)
    if tag == 2 then
        self.ui.node_particleProgress:removeAllChildren(true)
        for i=1,2 do
            local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/"..name)--gloryProgress
            if nil ~= particle1 then
                self.ui.node_particleProgress:addChild(particle1)
                particle1:setPosition(CCPoint(0, 0))
            end
        end
    end
end

function ExtensionMainView:setPropTipsNodeInfo()
    local tbl = DataController.ExtensionDataController:getBuildExtensionInfo(self.buildKey)
    if not tbl then
        return
    end

    local function addLabel(node,txt,pos,color)
        local label = cc.Label:create()
        label:setAnchorPoint(cc.p(0, 0.5))
        label:setSystemFontSize(16)        
        label:setColor(color)
        label:setString(txt)
        label:setPosition(pos)
        node:addChild(label)
    end

    local count = 1    
    for k,v in pairs(tbl) do        
        local name = v:getProperty("name")
        self.ui["m_extensionPartName"..count]:setString(getLang(name))
        --扩建
        local dialog = v:getProperty("Dialog")
        local value = v:getProperty("values")
        local level = v:getProperty("level")
        if level == "0" then
            value = "0"
        end
        if v:getProperty("values_type") == "1" then
            value = string.format( "%.2f%%",value)
        else
            value = string.format( "%d",value)
        end
        self.ui["m_propInfoNode"..count]:removeAllChildren()
        local txt1 = getLang("194000").."\t"..getLang(dialog).." +"..value
        addLabel(self.ui["m_propInfoNode"..count],txt1,ccp(0,10),cc.c3b(222,222,222))
        --改造
        if v:isRenovationState() then
            dialog = v:getRenovationProp("Dialog")
            local eff = v:getRenovationProp("effect")               
            for _,num in pairs(eff or {}) do
                value = num
                break
            end
            if v:getRenovationProp("values_type") == "1" then
                value = string.format( "%.2f%%",value)
            else
                value = string.format( "%d",value)
            end
            local stage = tonumber(v:getRenovationProp("stage"))
            local txt2 = getLang("194001").."\t"..getLang(quality2Dialog[math.min(stage,6)])..getLang(dialog).." +"..value
            local color = getRGBByQuality(math.min(stage,6))
            addLabel(self.ui["m_propInfoNode"..count],txt2,ccp(0,-10),color)
        else
            local txt2 = getLang("194001").."\t"..getLang("165135")
            addLabel(self.ui["m_propInfoNode"..count],txt2,ccp(0,-10),cc.c3b(222,20,20))
        end
        count = count + 1
    end
    count = count - 1
    --位置调整
    if count == 1 then
        self.ui.m_extensionPartName1:setPositionY(145)
        self.ui.m_propInfoNode1:setPositionY(105)
    elseif count == 2 then
        self.ui.m_extensionPartName1:setPositionY(175)
        self.ui.m_propInfoNode1:setPositionY(145)

        self.ui.m_extensionPartName2:setPositionY(105)
        self.ui.m_propInfoNode2:setPositionY(75)
    end
end

function ExtensionMainView:onClickBtnJump()
    local view = Drequire("game.activity.ExtendBuild.ExtendBuildView"):create()
    PopupViewController:call("addPopupInView", view)
end

function ExtensionMainView:getActId()
    return "57554"
end

function ExtensionMainView:timeNotOpen()
    local actId = self:getActId()
    return not ActivityController.getInstance():isActivityOpenWithTime(actId)
end

return ExtensionMainView