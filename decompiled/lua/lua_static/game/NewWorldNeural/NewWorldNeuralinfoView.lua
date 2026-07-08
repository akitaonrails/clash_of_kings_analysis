-- 新联盟据点_NEUTRAL_OP 专用详情弹窗（精简自 C++ TerritoryInfoDetailView：无联盟领地/塔/旗等分支）
-- 仅校验 WorldCityType.NEUTRAL_OP；拉取详情走占位协议，界面复用 TerritoryInfoDetailView_lua.ccbi

local NewWorldNeuralinfoView = class("NewWorldNeuralinfoView", function()
    return PopupBaseView:call("create")
end)
NewWorldNeuralinfoView.__index = NewWorldNeuralinfoView


local NewWorldNeuralControllerModule = require("game.NewWorldNeural.NewWorldNeuralController")
local NeuralController = NewWorldNeuralControllerModule.getInstance()
local OpState = NewWorldNeuralControllerModule.OpState
local FieldKey = NewWorldNeuralControllerModule.FieldKey


local  NeuralArmsCell = class(" NeuralArmsCell", cc.Layer) --
--部队的详情Cell 通用的CCBI 如果新增东西 注意ccbi差距
local  NeuralDragonCell = class("NeuralDragonCell", cc.Node)
local  NeuralGeneralsCell = class("NeuralGeneralsCell", cc.Node)
local  NeuralSoldierCell = class("NeuralSoldierCell", cc.Node)

local function getOpStateLabelColorC3b(opState)
    local s = tonumber(opState)
    if s == OpState.OpenUnclaimed or s == OpState.OccupiedContesting or s == OpState.OccupiedPostShield then
        return utils.c3bFromColorKey("D52B2B")
    end
    return utils.c3bFromColorKey("BCBCBC")
end

local function isMemberLeader(data)
    if not data then
        return false
    end
    if data.m_isLeader then
        return true
    end
    local leader = data.leader
    return leader == "1" or leader == 1 or leader == true
end

--- 展开详情区域额外高度（与 NeuralArmsCell:updateSoldier 中 addH 保持一致）
local function computeMemberExpandedAddH(data, isLeaderUser, myUid)
    if not data or data.type == 2 or not data.m_open then
        return 0
    end
    local num = #(data.soldiers or {})
    if data.petDragon then
        num = num + 1
    end
    if data.newGeneral then
        num = num + 1
    end
    local row = num / 2 + (num % 2 == 0 and 0 or 1)
    local addH = row * 100 + 60
    if isLeaderUser and data.uid and data.uid ~= myUid and not isMemberLeader(data) then
        addH = addH + 80
    end
    return addH
end


function NewWorldNeuralinfoView:create(params,cityIndex)
    local view = NewWorldNeuralinfoView.new()
    Drequire("game.NewWorldNeural.NewWorldNeuralinfoView_ui"):create(view, 0)
    if view:initView(params,cityIndex) then
        return view
    end
    return nil
end

function NewWorldNeuralinfoView:ctor()
    self.m_cityIndex = 0
    self.m_cityInfo = nil
    self.m_detailTbl = nil
    self.m_isProcessingEmptyCell = false
end

function NewWorldNeuralinfoView:initView(params,cityIndex)
     
     self.m_param = params or {}

    self.m_cityIndex = cityIndex or 0
    self.m_cityInfo = WorldController:call("getCityInfoByIndex", self.m_cityIndex)
    self.m_params = params or {}

    local cityLuaMap = self.m_cityInfo and self.m_cityInfo:call("getLuaMap")
    self.m_opState = tonumber(self.m_param[FieldKey.opState]) or tonumber(cityLuaMap and cityLuaMap[FieldKey.opState])

    local opConfigId = self.m_param[FieldKey.opConfigId] or (cityLuaMap and cityLuaMap[FieldKey.opConfigId])
    self.config = NeuralController:getBuildInfo(opConfigId)
   
    self.ui.m_tipsLabel:setString(getLang("53169940"))
    if not self.m_cityInfo then
        return false
    end
    local cityType = tonumber(self.m_cityInfo:getProperty("luaType") or 0)
    if cityType ~= WorldCityType.NEUTRAL_OP then
        Dprint("NewWorldNeuralinfoView: cityType ~= NEUTRAL_OP", cityType)
        return false
    end
     
     self.ui.m_titleTxt:setString(getLang("53169837"))
     self.ui.m_pLabelArmsTittle:setString(getLang("53169838"))
     self.ui.m_pLabelPlayerNT:setString(getLang("53169839"))

     if self.config and self.config.name and self.config.name ~= "" then
        self.ui.m_pLabelName:setString(getLang(self.config.name))
    else
        self.ui.m_pLabelName:setString(getLang("53169801"))
    end

    -- local langId = NewWorldNeuralControllerModule.getOpStateDisplayLangId(self.m_opState)
    -- self.ui.m_pLabelState:setString(getLang(langId))
    -- local c3b = getOpStateLabelColorC3b(self.m_opState)
    -- if c3b then
    --     self.ui.m_pLabelState:setColor(c3b)
    -- end

    self:applySpritePicFromConfig()

    return true
end

--- 与 newWorldNeuralTile:createBuildingView 一致：根据配置 pic 字段换图
function NewWorldNeuralinfoView:applySpritePicFromConfig()
    local spr = self.ui.m_pSpritePic
    if not spr or not self.config then
        return
    end
    local pic = self.config.pic
    if not pic or pic == "" then
        return
    end
    CCLoadSprite:call("loadDynamicResourceByName", "NeutralOp_face")
    local fileName = pic
    if not string.find(fileName, "%.png$") then
        fileName = fileName .. ".png"
    end
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(fileName)
    if frame then
        spr:setSpriteFrame(frame)
        return
    end
    local sf = CCLoadSprite:call("getSF", fileName)
    if sf then
        spr:setSpriteFrame(sf)
    end
end

function NewWorldNeuralinfoView:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function NewWorldNeuralinfoView:onInfoClick(pSender, event)
    self:playClickSound()
    -- 占位：需要说明弹窗时再接 FAQ / 活动介绍
      local params = {}
    params.title = getLang("53119871")
    params.info = getLang("53169840")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function NewWorldNeuralinfoView:onButtonInfo(pSender, event)
    self:playClickSound()
    -- NEUTRAL_OP 无联盟撤军逻辑
      local view = Drequire("game.NewWorldNeural.NeuralActivityArmsView"):create(self.m_realMembers)
    if view then
        PopupViewController:addPopupView(view)
    end
end


function NewWorldNeuralinfoView:updateView(tbl)
   Dprint("NewWorldNeuralinfoView:updateView",tbl)
    self.m_members = {}
   -- tbl.members or {}
    self.m_realMembers = tbl.members or {}
    self.ui.m_pLabelPlayerNums:setString(#self.m_realMembers)

    local cur = tbl.currSoldiers and tbl.currSoldiers ~= "" and tonumber(tbl.currSoldiers) or 0
    local max = tbl.maxSoldiers and tbl.maxSoldiers ~= "" and tonumber(tbl.maxSoldiers) or 0

    self.ui.m_pLabelArms:setString(getLang("102173",cur,max))

    self.m_isLeaderUser = false
    local myUid = PlayerInfoController:getUid()
    for  index = 1,# (tbl.members or {}) do 
        local data = tbl.members[index]
        data.type = 1
         data.index = 1
        data._selectKey = tostring(index)
        data.m_isLeader = isMemberLeader(data)
        if data.uid == myUid and data.m_isLeader then
            self.m_isLeaderUser = true
        end
        self.m_members[# self.m_members + 1 ] = data
    end 
     
    local tmpNum = 100 - #self.m_members

    tmpNum = math.max(tmpNum,0)
    for  index =1,tmpNum do 
        local data = {} 
        data.type = 2
        data.m_open = false
      data.index = index + 1
      
        self.m_members[# self.m_members + 1 ] = data
    end 
    self:initWarTableView()
  
end
function NewWorldNeuralinfoView:onEnter()
  self.m_isProcessingEmptyCell = false
 
  gNotifierCenter:listen("world.get.occupied.troops", self.updateView, self)
  gNotifierCenter:listen("NeuralActivity.jumpToMemberDetail", self.jumpToMemberFromActivity, self)
  NeuralController:reqNewWorldNeuralArms(self.m_cityIndex)
end

function NewWorldNeuralinfoView:initWarTableView()

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeTable:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeTable:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function NewWorldNeuralinfoView:tableCellAtIndex(tabView, idx)
	if (idx >= #self.m_members) then return end
    
    local luaIndex  = idx +1 
	local warInfo  =  self.m_members[luaIndex]
	local cell = tabView:dequeueCell()
	if not cell then
		cell =NeuralArmsCell:create() --默认为0
        local function setSelect(selectKey)
            --Dprint("[NW_CELL] setSelect called, selectKey=" .. tostring(selectKey))
            for k,v in pairs(self.m_members) do
                if v.type  ~= 2 and selectKey == v._selectKey then 
                    --Dprint("[NW_CELL] toggle m_open: " .. tostring(v.m_open) .. " -> " .. tostring(not v.m_open) .. " index=" .. tostring(v.index))
                    v.m_open = not v.m_open 
                    break
                end 
             end

             performWithDelay(self, function()
                 if self.m_tableView then
                     self.m_tableView:reloadData()
                     if self.m_members[luaIndex] and self.m_members[luaIndex].m_open then
                         self:_scrollMemberTableToLuaRow(luaIndex)
                     end
                 end
             end, 0)
             
        end
        cell:setSelectFun(setSelect)
        cell:setEmptyCellFun(function()
            self:onEmptyCellClick()
        end)
	end

	--Dprint("[NW_CELL] cellAtIndex idx=" .. idx .. " type=" .. tostring(warInfo.type) .. " index=" .. tostring(warInfo.index) .. " m_open=" .. tostring(warInfo.m_open) .. " recycled=" .. tostring(cell ~= nil))
	cell:setLeaderContext(self.m_isLeaderUser, self.m_cityIndex)
	cell:updateView(warInfo)
	return cell
end

function NewWorldNeuralinfoView:numberOfCellsInTableView(tabView)
   
	return #self.m_members
end



function NewWorldNeuralinfoView:cellSizeForTable(tabView, idx)
    
    local luaIndex = idx + 1
    if  luaIndex > #self.m_members then return 640, 120 end  

    local data = self.m_members[luaIndex]
    if data.m_open and data.type ~= 2 then
        local addH = computeMemberExpandedAddH(data, self.m_isLeaderUser, PlayerInfoController:getUid())
        return 640, 120 + addH
    end
	return 640, 120
end


function NewWorldNeuralinfoView:onExit()
  gNotifierCenter:ignore("world.get.occupied.troops", self.updateView, self)
  gNotifierCenter:ignore("NeuralActivity.jumpToMemberDetail", self.jumpToMemberFromActivity, self)
end

function NewWorldNeuralinfoView:onBackCommon()
    self:playClickSound()
    self:call("closeSelf")
end

function NewWorldNeuralinfoView:onEmptyCellClick()
    --Dprint("[NW_CELL] onEmptyCellClick ENTER, isProcessing=" .. tostring(self.m_isProcessingEmptyCell))
    if self.m_isProcessingEmptyCell then
        --Dprint("[NW_CELL] onEmptyCellClick BLOCKED by processing flag")
        return
    end
    self.m_isProcessingEmptyCell = true

    local memberCount = #(self.m_realMembers or {})
    local warningTips = ToolController:call("getBeforeBattleWarning")
    --Dprint("[NW_CELL] onEmptyCellClick memberCount=" .. memberCount)

    if memberCount > 0 then
        local function doSupport()
            self:call("closeSelf")
            YuanJunTipView:call("openYuanYunView", self.m_cityIndex, WorldCityType.NEUTRAL_OP, 0)
        end
        if warningTips ~= "" then
            YesNoDialog:call("show", warningTips, cc.CallFunc:create(doSupport))
        else
            doSupport()
        end
    else
        local function doBattle()
            self:call("closeSelf")
            WorldController:call("openMarchDeploy", self.m_cityIndex, 1, 0, MarchMethodType.MethodBattle)
        end
        if warningTips ~= "" then
            YesNoDialog:call("show", warningTips, cc.CallFunc:create(doBattle))
        else
            doBattle()
        end
    end
end

--- 兵力构成弹窗关闭后：滚动列表到对应玩家并展开驻军详情（selectKey 与 m_members[]. _selectKey 一致）
function NewWorldNeuralinfoView:jumpToMemberFromActivity(selectKey)
    selectKey = selectKey and tostring(selectKey)
    if not selectKey or not self.m_members or not self.m_tableView then
        return
    end
    local targetIdx = nil
    for i, v in ipairs(self.m_members) do
        if v.type ~= 2 and v._selectKey and tostring(v._selectKey) == selectKey then
            targetIdx = i
            v.m_open = true
            break
        end
    end
    if not targetIdx then
        return
    end
    self.m_tableView:reloadData()
    local selfRef = self
    performWithDelay(self, function()
        selfRef:_scrollMemberTableToLuaRow(targetIdx)
    end, 0)
end

function NewWorldNeuralinfoView:_scrollMemberTableToLuaRow(luaRowIndex)
    if not self.m_tableView or not luaRowIndex or luaRowIndex < 1 then
        return
    end
    local viewSize = self.ui.m_pNodeTable:getContentSize()
    local offsetHeight = 0
    for i = 1, luaRowIndex - 1 do
        local _, h = self:cellSizeForTable(self.m_tableView, i - 1)
        offsetHeight = offsetHeight + (h or 0)
    end
    local cy = viewSize.height - self.m_tableView:getContentSize().height + offsetHeight
    local maxOff = self.m_tableView:maxContainerOffset()
    local minOff = self.m_tableView:minContainerOffset()
    cy = math.max(minOff.y, math.min(maxOff.y, cy))
    self.m_tableView:setContentOffset(cc.p(0, cy))
end


function NeuralArmsCell:create(params)
    local view = NeuralArmsCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NeuralArmsCell.ccbi",0,nil,true, nil)
    if  view:initView() then  return view end 
end 

function NeuralArmsCell:initView() 
    
    self.myUid = PlayerInfoController:getUid()
    self.isLeaderUser = false
    self.m_cityIndex = 0
    if self.ui.m_daJieBtn then
        self.ui.m_daJieBtn:setVisible(false)
    end
    if self.ui.m_goHomeBtn then
        self.ui.m_goHomeBtn:setVisible(false)
    end

    local touchLayer = self.ui.m_pLayerTouch or cc.Layer:create()
    if not self.ui.m_pLayerTouch then
	    self:addChild(touchLayer)
	end

    local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)


    return true
end 


function NeuralArmsCell:setSelectFun(fun)
    self.setSelectDelegate = fun
end 

function NeuralArmsCell:setEmptyCellFun(fun)
    self.emptyCellDelegate = fun
end

function NeuralArmsCell:setLeaderContext(isLeaderUser, cityIndex)
    self.isLeaderUser = isLeaderUser or false
    self.m_cityIndex = cityIndex or 0
end

function NeuralArmsCell:canShowRepatriateBtn()
    if not self.m_data or self.m_data.type == 2 or not self.m_data.m_open then
        return false
    end
    if not self.isLeaderUser then
        return false
    end
    if self.m_data.m_isLeader then
        return false
    end
    if self.m_data.uid == self.myUid then
        return false
    end
    local uuid = self.m_data.uuid
    return uuid and tostring(uuid) ~= ""
end

function NeuralArmsCell:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function NeuralArmsCell:onTouchBegan(x, y) 
    
    local hitNode = self.ui.m_pLayerTouch or self.ui.m_clickArea
    if (isTouchInside(hitNode, x, y)) then
		self.m_touchPoint = ccp(x, y)
		self.m_touchData = self.m_data -- 捕获触摸时刻的数据，防止 reloadData 后被复用替换
		--Dprint("[NW_CELL] onTouchBegan type=" .. tostring(self.m_data and self.m_data.type) .. " index=" .. tostring(self.m_data and self.m_data.index) .. " _selectKey=" .. tostring(self.m_data and self.m_data._selectKey))
		return true
	end

    return false
end 


function NeuralArmsCell:onTouchEnded(x, y)  
    if not self.m_touchPoint then
        return
    end

    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then
        self.m_touchPoint = nil
        self.m_touchData = nil
        return
    end

    self:playClickSound()

    local touchData = self.m_touchData
    local currentData = self.m_data
    self.m_touchPoint = nil
    self.m_touchData = nil

    --Dprint("[NW_CELL] onTouchEnded touchType=" .. tostring(touchData and touchData.type) .. " touchIndex=" .. tostring(touchData and touchData.index) .. " currentType=" .. tostring(currentData and currentData.type) .. " currentIndex=" .. tostring(currentData and currentData.index))

    if not touchData then
        --Dprint("[NW_CELL] onTouchEnded touchData is nil, SKIP")
        return
    end
   
   if touchData.type == 2 then 
        --Dprint("[NW_CELL] onTouchEnded -> emptyCellDelegate")
        if self.emptyCellDelegate then
            self.emptyCellDelegate()
        end

    else
        --Dprint("[NW_CELL] onTouchEnded -> setSelectDelegate key=" .. tostring(touchData._selectKey))
        if self.setSelectDelegate then 
            self.setSelectDelegate(touchData._selectKey)
        end 
    end 

end


function NeuralArmsCell:updateViewNone()
    self.ui.m_unUseNode:setVisible(true)
    self.ui.m_moveNode:setVisible(false)
    self.ui.m_tipTxt:setString(getLang("53169907"))
    self.ui.m_renderBg:setContentSize(cc.size(620,110))
    if self.ui.m_pLayerTouch then
        self.ui.m_pLayerTouch:setContentSize(cc.size(640, 120))
    end
end 

function NeuralArmsCell:updateViewArms()
     self.ui.m_moveNode:setVisible(true)
     self.ui.m_unUseNode:setVisible(false)
    self.ui.m_soldierNode:removeAllChildren()
    self.ui.m_moveNode:setPosition(ccp(0, 0))
    self.ui.m_soldierNode:setPosition(ccp(0, 0))
    self.ui.m_renderBg:setContentSize(cc.size(620,110))
    if self.ui.m_pLayerTouch then
        self.ui.m_pLayerTouch:setContentSize(cc.size(640, 120))
    end

    self.ui.m_icon:removeAllChildren()
    self.ui.m_nameTxt:setString(self.m_data.name)
    

    local numStr = getLang("108557")..":"..self.m_data.totalTroops or 0
    self.ui.m_armyNum:setString(numStr)

    self:updateSoldier()
    self:setIconView()
    self.ui.m_arrow:setRotation(self.m_data.m_open and 90 or 0)
    self.ui.m_lineBg:setVisible(self.m_data.m_open)
end 

function NeuralArmsCell:updateView(data)
    self.m_data = data  
    Dprint(data)
    
     self.ui.m_soldierNode:removeAllChildren()

    if data.type == 2 then 
        self:updateViewNone()
    else 
        self:updateViewArms()
    end 
    
end 


function NeuralArmsCell:setIconView()
        self.ui.m_nodeCaptain:setVisible(false)
       
    if self.m_data.generals and #self.m_data.generals > 0 then 
        self.ui.m_icon:removeAllChildren()
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", self.m_data.uid, self.m_data.pic, self.m_data.picfraId, self.m_data.picVer or 0, 84)
        self.ui.m_icon:addChild(headIcon)
        self.ui.m_nodeCaptain:setVisible(self.m_data.m_isLeader)
    else 
        self.ui.m_icon:removeAllChildren()
        local iconName = ArmyController:call("getArmyIconById",self.useArmyId,self.m_data.race)
        local icon = CCLoadSprite:call("createSprite",iconName)

        CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 84, true)
        
        self.ui.m_icon:addChild(icon)

    end 
    
end 
function NeuralArmsCell:updateSoldier() 

    self.ui.m_soldierNode:removeAllChildren()

    self.useArmyId = ""
    local maxCount = 0 
    local count = 0 

    
    for index = 1,#self.m_data.soldiers do 
        local  data = self.m_data.soldiers[index]
        count = tonumber(data.count)
        if count > maxCount then 
            maxCount = count
            self.useArmyId = data.armyId
        end 
    end 
   
  
    if self.m_data.m_open then 
        local totalNum =  #self.m_data.soldiers
        if self.m_data.petDragon  then 
            totalNum = totalNum + 1
        end 

        if self.m_data.newGeneral  then 
            totalNum = totalNum + 1
        end 
         
        local num = totalNum
        
        local row = num/2 + (num%2==0 and 0 or 1)
        local addH = row*100 + 60
        if self:canShowRepatriateBtn() then
            addH = addH + 80
        end

        self.ui.m_moveNode:setPosition(ccp(0, addH))
        self.ui.m_soldierNode:setPosition(ccp(0, addH))
        self.ui.m_renderBg:setContentSize(cc.size(620,110+addH))
        if self.ui.m_pLayerTouch then
            self.ui.m_pLayerTouch:setContentSize(cc.size(640, 120 + addH))
        end
 
        local j = 0
        local i = 0
        if  self.m_data.petDragon  then
            
            local  node = NeuralDragonCell:create(self.m_data.petDragon)
            node:setPosition(ccp(40,-100))
            j = 1
            self.ui.m_soldierNode:addChild(node)
        end 
        
        if  self.m_data.newGeneral then 
            
            local  node = NeuralGeneralsCell:create(self.m_data.newGeneral)
            node:setPosition(ccp(40,-100))
            j = j + 1

            if j == 1 then 
                node:setPosition(ccp(40, -100))
            elseif j == 2 then 
                node:setPosition(ccp(330, -100))
            end 

            self.ui.m_soldierNode:addChild(node)
        end 


        for  k, v in pairs(self.m_data.soldiers) do
             local data = {}
             data.army = v
             data.name = self.m_data.name
             data.raceType = self.m_data.race

             local  node = NeuralSoldierCell:create(data)
             local rowIndex = math.floor((i+j)/2) 
             local col  = (i+j)%2
             local x = (col == 0) and 40 or 330
             local y =  -100-rowIndex*100
             node:setPosition(ccp(x,y))
             i = i + 1
            
             self.ui.m_soldierNode:addChild(node)

             count =  tonumber(v.count) 
             if count > maxCount then 
                maxCount = count
                self.useArmyId = data.armyId
            end 
        end

        if self:canShowRepatriateBtn() then
            local m_cancelBtn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "BTN_lvanniu.png"))
            CCCommonUtilsForLua:call("setButtonTitle", m_cancelBtn, getLang("115157"))
            m_cancelBtn:addHandleOfControlEvent(function()
                self:onRepatriateClick()
            end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
            m_cancelBtn:setPreferredSize(cc.size(210, 50))
            m_cancelBtn:setAnchorPoint(ccp(0.5, 0.5))
            m_cancelBtn:setScale(0.8)
            m_cancelBtn:setPosition(ccp(300, -addH + 100))
            self.ui.m_soldierNode:addChild(m_cancelBtn)
        end
    else 
        
        self.ui.m_moveNode:setPosition(ccp(0, 0))
        self.ui.m_soldierNode:setPosition(ccp(0, 0))

        -- local haveTime =  (self.m_data.m_arrivalTime or 0)  -  GlobalData:call("getWorldTime")
        -- local totalTime = (self.m_data.m_arrivalTime or 0)  -  (self.m_data.m_startTime or 0) 
        
        -- if (haveTime < 0 and self.m_data.m_index == 2) or (not self.m_data.m_canUse) then
                   
        --     if  (haveTime < 0 and self.m_data.m_index == 2) then
        --         self.ui.m_unUseNode:setVisible(false)
        --         self.ui.m_scienceNode:setVisible(true)
        --         self.ui.m_scienceTxt:setString(getLang("115219"))
        --     end 
        --     self.ui.m_tipTxt:setString(getLang("115145"))
        --     self.ui.m_tipTxt:setColor(cc.c3b(120,120,120))
        -- else 
        --     self.ui.m_tipTxt:setColor(cc.c3b(169,183,189))
        -- end

        self.ui.m_renderBg:setContentSize(cc.size(620,110))
    end 

end 





function NeuralArmsCell:onEnter() 
    
   
end 

function NeuralArmsCell:onExit() 
  
end 

function NeuralArmsCell:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function NeuralArmsCell:onRepatriateClick()
    self:playClickSound()
    local uuid = self.m_data and self.m_data.uuid
    if not uuid or tostring(uuid) == "" then
        return
    end
    NeuralController:reqRepatriateOccupiedMember(uuid, self.m_cityIndex)
end


function NeuralDragonCell:create(params)
    local view = NeuralDragonCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NeuralDragonCell.ccbi",0,nil,true,{})
   
    if  view:initView(params) then  return view end 
end 

function NeuralDragonCell:initView(params) 

    self.army = params

    local  armyId =  self.army.itemId 
    local  baseId = CCCommonUtilsForLua:getPropById(armyId, "base_id")
    local  name =   getLang(CCCommonUtilsForLua:getPropById(baseId, "name")) 
     
    self.ui.m_nameTxt:setString(name)
     
    local intimacy = tonumber(self.army.friendShip) 
    local intimacyTotal = tonumber(CCCommonUtilsForLua:getPropById(armyId, "friendship")) 
    local per = 0
    if (intimacyTotal > 0) then
        per = intimacy * 100 / intimacyTotal
    end 
    
    local sPer =  math.floor(per).. "%"
    self.ui.m_numTxt:setString(getLang("164330",sPer))

    local num1 =  CCCommonUtilsForLua:getPropByIdGroup("arms",tostring(armyId),"level")
    local pic = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))

   
    local picName = CCCommonUtilsForLua:getPropById(baseId, "head_icon")..".png"
    local skinId = self.army.skinId
    
    if  skinId ~= "" then 
        local DragonSkinManager = Drequire("game.NewDragon.DragonSkin.DragonSkinManager")
        local name = DragonSkinManager:getSkinName(skinId)
        local pic = DragonSkinManager:getSkinHeadIcon(skinId) 

        if  name and name ~= "" then self.ui.m_nameTxt:setString(getLang(name))  end 

        if pic and pic ~= "" then 
         picName = pic..".png"
        end 
    end 
    
    local icon = CCLoadSprite:createSprite(picName)
    if icon then 
        icon:setScale(0.7)
        self.ui.m_icon:removeAllChildren()
        self.ui.m_icon:addChild(icon)
    end 

    local levelLabel = CCLabelIF:call("create","")
    levelLabel:call("setHorizontalAlignment",cc.TEXT_ALIGNMENT_LEFT)
    levelLabel:call("setString","Lv."..CCCommonUtilsForLua:getPropById(armyId, "level"))
    levelLabel:call("setFontSize",18)
    levelLabel:call("setColor",cc.c3b(236,198,88))
    levelLabel:setPositionY(-30)
    self.ui.m_icon:addChild(levelLabel)
  
    return true
end 


----------------------------------------------------------------
function NeuralGeneralsCell:create(params)
    local view = NeuralGeneralsCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NeuralDragonCell.ccbi",0,nil,true,{})
   
    if  view:initView(params) then  return view end 
end 

function NeuralGeneralsCell:initView(params) 

    self.army = params

    local  itemId =  self.army.generalId 
    local  marchSkinId =  self.army.marchSkinId or ""
    local  name =   getLang(CCCommonUtilsForLua:getPropById(itemId, "title")) 
    local  num =   getLang(CCCommonUtilsForLua:getPropById(itemId, "name"))
    self.ui.m_nameTxt:setString(name)
    self.ui.m_numTxt:setString(num)
     
    local pic = CCCommonUtilsForLua:getPropById(itemId,"pic")
    
    if marchSkinId ~= "" then 
        pic = pic .. "_"..marchSkinId
    end 

    local cf =  CCLoadSprite:call("getSF", pic..".png") 
    
    if not cf then 
        pic = "hero_head_1.png"
    end 

    local icon = CCLoadSprite:call("createSprite",pic..".png")
    self.ui.m_icon:removeAllChildren()
    if icon then 
        icon:setScale(0.7)
        self.ui.m_icon:addChild(icon)
    end 

    local levelLabel = CCLabelIF:call("create","")
    levelLabel:call("setHorizontalAlignment",cc.TEXT_ALIGNMENT_LEFT)
    levelLabel:call("setString","Lv."..self.army.level)
    levelLabel:call("setFontSize",18)
    levelLabel:call("setColor",cc.c3b(236,198,88))
    levelLabel:setPositionY(-30)
    self.ui.m_icon:addChild(levelLabel)

    return true
end 

function NeuralSoldierCell:create(params)
    local view = NeuralSoldierCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NeuralDragonCell.ccbi",0,nil,true,{})
   
    if  view:initView(params) then  return view end 
end 

function NeuralSoldierCell:initView(params) 
    self.army = params.army
    self.playerName = params.m_name
    self.raceType = params.m_raceType
    
    local  armyId =  self.army.armyId 
    local  armyName = ArmyController:call("getArmyNameById",tostring(armyId),self.raceType)
    local  icon = ArmyController:call("getArmyIconById", tostring(armyId),self.raceType)
    local  count = self.army.count

    local num1 =  CCCommonUtilsForLua:getPropByIdGroup("arms",tostring(armyId),"level")
    local pic = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))

    self.ui.m_icon:removeAllChildren()
    self.ui.m_nameTxt:setString(armyName)
    self.ui.m_numTxt:setString(CC_CMDITOA(tonumber(count)))
    
    local tempPic = ""
    if  GlobalDataCtr.getPlayerName() == self.playerName then 
        local star = ArmyController:call('getStarlvById', armyId)
        tempPic = SoldierIconCell:call("create", icon, 132,armyId,true,tonumber(star))
    else 
        local star = self.army.star
        tempPic = SoldierIconCell:call("create", icon, 132,armyId,false,tonumber(star))
    end

    if tempPic then 
        tempPic:setScale(0.7)
        self.ui.m_icon:addChild(tempPic)
    end 
    
    self.ui.m_icon:addChild(pic)
    pic:setPositionY(-30)
    return true
end 
return NewWorldNeuralinfoView
