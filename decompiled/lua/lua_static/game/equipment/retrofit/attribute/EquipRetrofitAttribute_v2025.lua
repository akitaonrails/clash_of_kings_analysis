-- @Author: yanwei
-- @Date: 2022-01-11 10:44:54
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-01-11 10:44:54
-- 额外属性改造
local EquipRetrofitAttribute_v2025 = class('EquipRetrofitAttribute_v2025', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')


local ButtonSmoker = Drequire("Editor.ButtonSmoker")

local EquipRetrofitAttribute_Cell_v2025 = class('EquipRetrofitAttribute_Cell_v2025', cc.Layer)
local EquipRetrofitAttribute_Cell1_v2025 = class('EquipRetrofitAttribute_Cel1l_v2025',cc.Layer)


local initNodeMap = {}

function EquipRetrofitAttribute_v2025:create(eUuid)
    local view = EquipRetrofitAttribute_v2025.new()
    Drequire("game.equipment.retrofit.attribute.EquipRetrofitAttribute_v2025_ui"):create(view, 1)
    if view:initView(eUuid) then
        return view
    end
end

function EquipRetrofitAttribute_v2025:initView(eUuid)
    self.m_eUuid = eUuid -- 装备uuid
    self.control = EquipRetrofitController:getInstance()
    self.retrofitModel = self.control:getRetrofitModel()
    self.configModel = self.control:getConfigModel()
    self.m_tabIdx = 1
    self.m_dataList = {}
    initNodeMap = {}
    
  -- self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self})
    self:initTabView()
    self:updateView(false)
    return true
end

function EquipRetrofitAttribute_v2025:initTabView()
        local height = self.ui.m_pNodeBottom:getPositionY()
        local height1 = self.ui.m_nodeList:getPositionY()
        local width =self.ui.m_nodeList:getContentSize().width
        self.ui.m_nodeList:setContentSize(cc.size(width, height1 - height))

        self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.ui.m_nodeList:addChild(self.m_tableView)
end 

function EquipRetrofitAttribute_v2025:updateView(showPowerAni)
    self.m_eInfo = EquipmentController:call("getMyEquipInfoByUuid", self.m_eUuid)
    self.m_equipId = self.m_eInfo:call('getEquipId')
    local retrofitAttrStr = self.m_eInfo:call('getRetrofitAttrStr')
    self.m_selectEffectId = nil -- 当前已选择的作用号Id
    -- 额外改造属性信息

    local tmp = self.retrofitModel:getRetrofitAttributes_Old(retrofitAttrStr, self.m_equipId )

    
    self.m_attributes = {}

    local curPower = 0
    for index = 1, # tmp do 
        local data = {} 
        data.isOpen = true 
        data.config = tmp[index]
        data.isPlayAction = false 
       
        local key = data.config.effectId
        local level = data.config.lv
        if  not  initNodeMap[key]  then 
             initNodeMap[key] = level
        end 
        
        if  initNodeMap[key] ~= level then 
            data.isPlayAction = true 
        end 

         self.m_attributes[#self.m_attributes + 1] = data

        if PowerCtrl:getInstance():isOpenEquipNewPower() then
            curPower = curPower + EquipmentController:getEquipmentAttPower(data.config.id, data.config.lv)
        end
    end 
    
    self.m_tableView:reloadData()

    if PowerCtrl:getInstance():isOpenEquipNewPower() and showPowerAni then
        local subPower = curPower - self.oldPower
        PowerCtrl:getInstance():showPowerAni(self, subPower)
    end
    self.oldPower = curPower

end

function EquipRetrofitAttribute_v2025:refreshTab()
    for index = 1, 2 do
        self.ui['m_btnTab'..index]:setEnabled(index ~= self.m_tabIdx)
        local isShowTabRpt = self.control:checkRetrofitAttributeRed(self.m_eInfo, index)
        self.ui['m_tabRedPt'..index]:setVisible(isShowTabRpt)
    end
end


function EquipRetrofitAttribute_v2025:checkIsAttributeOne()
    local attributeOne = false
    if GlobalDataCtr.checkIsGreenServer() and CCCommonUtilsForLua:isFunOpenByKey("attribute_one") and #self.m_dataList<=1 then
        attributeOne = true
    end
    return attributeOne
end

function EquipRetrofitAttribute_v2025:cellSizeForTable(tab, idx)
    local data =  self.m_attributes[idx + 1]
    if not data.isOpen then
        return 614, 60
    end
    return 614, 490
end
function EquipRetrofitAttribute_v2025:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = EquipRetrofitAttribute_Cell_v2025:create()
        local function setSelect(index,type)
            self.m_attributes[index].isOpen = not self.m_attributes[index].isOpen
            self.m_tableView:reloadData()
        end
        cell:setSelectFun(setSelect)
    end
    cell:refreshCell(self.m_attributes[idx+1], idx,self.m_eInfo,self.m_eUuid)
    return cell
end
function EquipRetrofitAttribute_v2025:numberOfCellsInTableView(tab, idx)
    return #self.m_attributes
end

function EquipRetrofitAttribute_v2025:onClickPros1()
    self.m_tabIdx = 1
    self:updateView(false)
end

function EquipRetrofitAttribute_v2025:onClickPros2()
    self.m_tabIdx = 2
    self:updateView(false)
end

function EquipRetrofitAttribute_v2025:onClickGet()
    -- 获取
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end



function EquipRetrofitAttribute_v2025:onClickRules()
    -- 说明
    --681820=说明 52376331=额外属性分页说明
    local ruleId = GlobalDataCtr.checkIsGreenServer() and "52802688" or "52376331"
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(ruleId),{title = getLang("681820")})
	PopupViewController:addPopupView(view)
end

function EquipRetrofitAttribute_v2025:onSelectAttribute(effectId)
    -- 点击更换属性
    -- 次数
    local equipCfg = self.configModel:getEquipDataById(self.m_equipId)
    local attribute_change = tonumber(equipCfg.attribute_change or 0)
    local attributeNum = self.m_eInfo:call('getRFTAttrNum')
    if attributeNum>=attribute_change then
        -- 52045096=今日次数已用完！
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52045096"))
        return
    end
    -- 判断金币
    local costCount = tonumber(equipCfg.attribute_change_gold or 0)
    local goldCount = GlobalData:call("getPlayerInfo"):getProperty("gold")
    local fix = CCCommonUtilsForLua:call("getEffectValueByNum", 6249)
    if  fix > 0 then
        local baseValue = costCount
        local checkValue = math.max(0, baseValue * (1 - fix/100))
        costCount = math.floor(checkValue)
    end
    if goldCount<costCount then
        YesNoDialog:call("gotoPayTips")
        return
    end
    local function clickyes()
        local cmdManager = self.control:getCmdManager()
        cmdManager:reqAttributeChange(self.m_eUuid, effectId, self.m_tabIdx-1)
    end
    --52376278=更换属性需要消耗金币，属性值受槽位等级的影响
    local str = self:checkIsAttributeOne() and getLang("52802689") or getLang("52376278")
    local btnNameStr = self:checkIsAttributeOne() and getLang("101274") or getLang("221267")
    local dialog = YesNoDialog:call("showButtonAndGold", str, cc.CallFunc:create(clickyes), btnNameStr, costCount)
end

function EquipRetrofitAttribute_v2025:onUpgradeAttribute()
    self:updateView(true)
end

function EquipRetrofitAttribute_v2025:onAttributeChange()
    self:updateView(true)
end

function EquipRetrofitAttribute_v2025:onEnter()
    gNotifierCenter:listen(Events.EquipRetrofitSelectAttribute, self.onSelectAttribute, self)
    gNotifierCenter:listen(Events.EquipRetrofitOnAttributeChange, self.onAttributeChange, self)
    gNotifierCenter:listen(Events.EquipRetrofitOnUpgradeAttribute, self.onUpgradeAttribute, self)
end

function EquipRetrofitAttribute_v2025:onExit()
    gNotifierCenter:ignoreScope(self)
end

-------------EquipRetrofitAttribute_Cell_v2025------------

function EquipRetrofitAttribute_Cell_v2025:create()
    local view = EquipRetrofitAttribute_Cell_v2025.new()
    utils.getExtendClass( "Template_ui" ):create(view,"EquipRetrofitAttribute_cell_v2025.ccbi",0,nil,true,{"onClickUp","onClickGet"})
    view:initCell()
    return view
end

function EquipRetrofitAttribute_Cell_v2025:initTouchHandle()

	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)

end 

function EquipRetrofitAttribute_Cell_v2025:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    
    if  self.ui.m_btnUp:isEnabled() and  isTouchInside(self.ui.m_btnUp, x, y) then 
         self:onCResponseFunction("openCResponseHandler")
    elseif touchInside(self.ui.m_pLayerTouch, x, y) then
        self.touchType = 1
    end
    return true

end

function EquipRetrofitAttribute_Cell_v2025:onTouchEnded(x, y)
     
     if isTouchInsideVis(self.ui.m_isOpen,x,y) and  self.touchType == 1 then
        
        if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

        if self.selectFun then 
		    self.selectFun(self.m_idx + 1)
	    end 
    end 

   self:onCResponseFunction("closeCResponseHandler")

   
   
	-- self: updateSelect(true)

end 
function EquipRetrofitAttribute_Cell_v2025:initCell()
    -- body
    self:initTouchHandle()
    ButtonSmoker:setText(self.ui.m_btnUp, "52376269")
    self.ui.m_pLabelProperty:setString(getLang("52247751"))
    self.ui.m_pLabelElevation:setString(getLang("52247753"))
    self.ui.m_pLabelCurrent:setString(getLang("52247752"))
    self.ui.m_pLabelCurrent1:setString(getLang("52247754"))
    self.ui.m_pLabelMax:setString(getLang("671749"))

    self.control = EquipRetrofitController:getInstance()
    self.retrofitModel = self.control:getRetrofitModel()
    self.configModel = self.control:getConfigModel()

    self:initCResponseHandler()
  
  --  self.ui.m_btnUp:setSwallowsTouches(false)
end



function EquipRetrofitAttribute_Cell_v2025:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        
    end
end


function EquipRetrofitAttribute_Cell_v2025:refreshBottom()
    -- 头部升级信息
   
    local sel = self.m_info.effectId ~= '0'
    -- self.ui.m_lblNone:setVisible(not sel)
    local maxLv = self.m_info.maxLv
     
    self.ui.m_pLabelMax:setVisible(self.m_info.lv >= maxLv)
    self.ui.m_btnUp:setVisible(self.m_info.lv < maxLv)

    self:updateItemNum()
   
    
    self.ui.m_btnUp:setEnabled(self.m_info.lv<maxLv)
end



function EquipRetrofitAttribute_Cell_v2025:updateItemNum()

    self.upgrading = false 
    local need_item = self.m_info.levelCfg.need_item
    need_item = string.split(need_item, ';')
    local itemId = need_item[1]
    self.m_itemId = itemId
    local needNum = tonumber(need_item[2])
    self.ui.m_nodeIcon:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(itemId, self.ui.m_nodeIcon, cc.size(50, 50))
    self.ui.m_nodeIcon:removeChildByTag(GOODS_BG_TAG)
    local userNum = Utils.getItemNum(itemId)
    local numStr = CC_ITOA_K(userNum)..'/'..CC_CMDITOA(needNum)
    self.ui.m_itemNum:setString(numStr)

    local color = cc.WHITE
    if userNum<needNum then
        color = cc.c3b(213, 43, 43)
    end
    self.ui.m_itemNum:setColor(color)
end 



function EquipRetrofitAttribute_Cell_v2025:setSelectFun(fun)
	self.selectFun = fun
end 

function EquipRetrofitAttribute_Cell_v2025:refreshCell(info, idx, m_eInfo,m_eUuid,isPlayAction)
    self.m_info = info.config
    self.m_idx = idx    
    self.is_open = info.isOpen
    self.isPlayAction = info.isPlayAction
    self.m_eInfo = m_eInfo
    self.m_eUuid = m_eUuid
    self.ui.m_pLabelName:setString(getLang("52376326")..(idx+1))
    self.ui.m_pLabelLevel:setString('Lv.'..self.m_info.lv)

    self.ui.m_isOpen:setScale(self.is_open and 0.8 or -0.8)
    self.ui.m_pNodeDown:setVisible(self.is_open)
    self.ui.m_pLayerTouch:setContentSize(self.is_open and cc.size(614, 490) or cc.size(614, 52))
    self.ui.m_mainNode:setPositionY(self.is_open and 490 or 60 )
    --self:setPositionY(self.is_open and 0 or 52)
    self:refreshBottom()
    self:refreshMiddle()
    
     if self.isPlayAction then
        CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect,self.ui.m_pLabelLevel,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_pLabelLevel))
    end
    
   
end

--刷新属性值
function EquipRetrofitAttribute_Cell_v2025:refreshMiddle()
    -- 底部可选列表
    local equipId = self.m_eInfo:call('getEquipId')
    self.m_dataList = self.retrofitModel:getRetrofitAttributeList_New(self.m_info.lv, self.m_info.id, equipId)
  
    Dprint("")
    
    self:initTabView()
end

function EquipRetrofitAttribute_Cell_v2025:initTabView()
    
    if not self.m_tableView then
        self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_nodeList:addChild(self.m_tableView)
    end 
   
    self.m_tableView:setTouchEnabled(#self.m_dataList > 5)
    
    self.m_tableView:reloadData()
end 

function EquipRetrofitAttribute_Cell_v2025:cellSizeForTable(tab, idx)
    return 614, 40
end
function EquipRetrofitAttribute_Cell_v2025:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = EquipRetrofitAttribute_Cell1_v2025:create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx, self.m_info,self.isPlayAction)
    return cell
end
function EquipRetrofitAttribute_Cell_v2025:numberOfCellsInTableView(tab, idx)
    return #self.m_dataList
end

function EquipRetrofitAttribute_Cell_v2025:onClickGet()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end 

function EquipRetrofitAttribute_Cell_v2025:onClickUp()
    -- 升级一次
    local attribute = self.m_info 
    local maxLv = attribute.maxLv
    if attribute.lv>=maxLv then
        return
    end
    
     self:onCResponseFunction("refreshClickNum")
     self.upgrading = true

    local cmdManager = self.control:getCmdManager()
    cmdManager:reqUpgradeAttribute(self.m_eUuid, self.m_idx)
end

function EquipRetrofitAttribute_Cell_v2025:onEnter()
    gNotifierCenter:listen("MSG_OLEGEND_TOOL_REFRESH", self.updateItemNum, self)
    registerScriptObserver(self, self.updateItemNum, "GOLDEXCHANGE_REFRESH_COMMAND")
      self:onCResponseFunction("onEnter")
end

function EquipRetrofitAttribute_Cell_v2025:onExit()
    gNotifierCenter:ignore("MSG_OLEGEND_TOOL_REFRESH", self.updateItemNum, self)
    CCSafeNotificationCenter:unregisterScriptObserver(self, "GOLDEXCHANGE_REFRESH_COMMAND")
    self:onCResponseFunction("onExit")
end

function EquipRetrofitAttribute_Cell_v2025:onCleanup()
     
end 

function EquipRetrofitAttribute_Cell_v2025:onCResponseFunction(name)

	if  self.mCResponse  then
		if self.mCResponse[name] then 
			self.mCResponse[name](self.mCResponse)
		end 
	end 
end 
function EquipRetrofitAttribute_Cell_v2025:initCResponseHandler()
     
	if not  CCCommonUtilsForLua:isFunOpenByKey("long_press_operation_2") then 
		return
	end 
	local params = {}
	params.continuou_data = {}
	params.longPress_data = {}
	params.moduleType = 3
	local callBack = function()
        
		if self.upgrading then 
			return 
		end 

  

		if not tolua.isnull(self) then

            local attribute = self.m_info 
            local maxLv = attribute.maxLv

            if attribute.lv <= maxLv then 
                local need_item = self.m_info.levelCfg.need_item
                need_item = string.split(need_item, ';')
                local itemId = need_item[1]
                local needNum = tonumber(need_item[2])
                local userNum = Utils.getItemNum(itemId)

                if userNum >= needNum then
                    self.upgrading = true
                    local cmdManager = self.control:getCmdManager()
                    cmdManager:reqUpgradeAttribute(self.m_eUuid, self.m_idx)
                    self.mCResponse:refreshRequestNum()
                else 
                     self.mCResponse.m_touchIdx = 0
                     self.ui.m_btnUp:setEnabled(false)
                end
               
             else 
                self.mCResponse.m_touchIdx = 0
                self.ui.m_btnUp:setEnabled(false)
             end  
			
		end
	end 


	params.longPress_data.requestCallback = callBack
	--params.continuou_data.offest = ccp(0,0)
	params.clickBtn = self.ui.m_btnUp
	params.obj = self
	self.mCResponse = Drequire("game.activity.ContinuousResponse.CResponseHandler"):create(params)
    
end 
----------------------------------属性-----------------------
function EquipRetrofitAttribute_Cell1_v2025:create()
    local view = EquipRetrofitAttribute_Cell1_v2025.new()
    utils.getExtendClass( "Template_ui" ):create(view,"EquipRetrofitAttribute_Cell1_v2025.ccbi",0,nil,true,{"onClickUp","onClickGet"})
    view:initCell()
    return view
end

function EquipRetrofitAttribute_Cell1_v2025:initCell()
    self.control = EquipRetrofitController:getInstance()
    self.retrofitModel = self.control:getRetrofitModel()
    self.configModel = self.control:getConfigModel()
end 

function EquipRetrofitAttribute_Cell1_v2025:refreshCell(info, idx,parent_info,isPlayAction)
    self.m_info = info
    self.m_idx = idx
   
    local effectCfg = info.effectCfg
    local nowValue = info.nowValue
    local maxValue = info.maxValue
    self.ui.m_lblDes1:setString(getLang(effectCfg.desc))
    self.ui.m_lblValue1:setString(DataController.LuaEffectController:getEffectFormatStr(effectCfg.effect, nowValue))
    self.ui.m_lblValue2:setString('('..DataController.LuaEffectController:getEffectFormatStr(effectCfg.effect, maxValue)..')')
     
    self.ui.m_pSpriteUp:setVisible( not (nowValue == maxValue))
    if nowValue == maxValue then 
        self.ui.m_lblValue3:setString("MAX")
        self.ui.m_lblValue3:setColor(cc.c3b(137,137,137))
        self.ui.m_lblValue3:setPositionX(-30)
    else 
         local nextValue = self.retrofitModel:getRetrofitAttributeNextValue(parent_info.id, tonumber(parent_info.lv),effectCfg.id)
         
        Dprint("")
        if nextValue then
            local curValue = tonumber(nextValue) - tonumber(nowValue)
            desc = DataController.LuaEffectController:getEffectFormatStr(effectCfg.effect, tostring(curValue))
            self.ui.m_lblValue3:setString(desc)
            self.ui.m_lblValue3:setColor(cc.c3b(18,195,38))
         --   self.ui.m_lblValue3:setPositionX(-29)
        end 
    end 
    
    -- if isPlayAction then
    --     CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect,self.ui.m_lblValue3,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_lblValue3))
    -- end
    
end 


return EquipRetrofitAttribute_v2025