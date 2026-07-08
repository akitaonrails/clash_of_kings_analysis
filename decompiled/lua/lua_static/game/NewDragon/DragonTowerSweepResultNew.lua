--[[
	龙塔扫荡结果界面
	2019.7.18	Awen
]]

local DragonTowerSweepResultNew = class("DragonTowerSweepResultNew", function() return PopupBaseView:create() end)
DragonTowerSweepResultNew.__index = DragonTowerSweepResultNew
local EFFECT_VALUE_DRAGON_TOWER = 6000 --付费用：龙塔试炼（含扫荡）奖励提高


local DragonTowerSweepResultNewCell = class("DragonTowerSweepResultNewCell", function()
    return cc.Layer:create()
end)

------------------------------------------ DragonTowerSweepResultNew Start --------------------------------------------
function DragonTowerSweepResultNew.create( dict )

    CCLoadSprite:call("loadDynamicResourceByName", "DragonTowerRewards_face")
	local view = DragonTowerSweepResultNew.new()
	Drequire("game.NewDragon.DragonTowerSweepResultNew_ui"):create(view, 5)
	if view:initView( dict ) then
		return view
	end

end


function DragonTowerSweepResultNew:touchLayerRegister()
    -- body
    local function touchHandle(eventType, x, y )
		if isTouchInside(self.ui.m_SpiteBg, x, y) then
			return 
		end 
		if isTouchInside(self.ui.m_TouchLayer, x, y)  then
			Dprint("touchHandle")
			if eventType == "began" then
				return true
			elseif eventType == "moved" then
			
			else
				
				PopupViewController:call("removePopupView", self)
			end
		end 
	end
	self.ui.m_pLayerTouch:registerScriptTouchHandler(touchHandle)
	self.ui.m_pLayerTouch:setTouchEnabled(true)
	self.ui.m_pLayerTouch:setSwallowsTouches(false)
end

function DragonTowerSweepResultNew:getMoreEffect()
    -- body
     self._isLuckyDay = false
    if CCCommonUtilsForLua:isFunOpenByKey("dragon_tower_reward") then
        local _act = ActivityController:call("getActObj", "57120")
        if _act then
            local _wtime = getWorldTime();
            self._isLuckyDay = _act:getProperty("startTime") < _wtime and _act:getProperty("endTime") > _wtime
        end
    end
    
    -- 周卡特权
    self.eValue = 1
    if (CCCommonUtilsForLua:isFunOpenByKey("status_card")) then
        local effctValue = CCCommonUtilsForLua:call("getEffectValueByNum", EFFECT_VALUE_DRAGON_TOWER)
        if (effctValue > 0) then
            self.eValue = 1 + effctValue / 100.0
        end
    end
end


function DragonTowerSweepResultNew:updateMoreText()
    -- body
    local  weeklyCardTittle = getLang("52512432","")

    if CCCommonUtilsForLua:isFunOpenByKey("status_card") then

        self.ui.m_pNodeTittle:setVisible(true)

		local effctValue = CCCommonUtilsForLua:call("getEffectValueByNum", EFFECT_VALUE_DRAGON_TOWER)
         
        local   effctString = effctValue > 0  and getLang("52512433") or getLang("52512434")

        
        local textFomat1 = "<s 18><c 885f3aff>"
        local textFomat2 = effctValue > 0 and "<c 00ff00ff>" or "<c ff0000ff>"
        --今©∫日还可获得{0}次奖励
        local text = textFomat1..getLang("52512432",textFomat2..effctString)
        local tempLb = cc.Label:createWithSystemFont(text, "Helvetica", 18)
        local width = tempLb:getContentSize().width
        
        local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
        --contentLabel:setPositionX(width/2)
        contentLabel:setPositionX(50)
        self.ui.m_pLabelEffect:removeAllChildren()
        self.ui.m_pLabelEffect:addChild(contentLabel)
		
	else
		self.ui.m_pNodeTittle:setVisible(false)
	end
end

function DragonTowerSweepResultNew:initView( dict )

    
	if dict == nil then return end
    self.v_data = dictToLuaTable(dict)

    if self.v_data == nil or self.v_data.layers == nil then
        return false
    end

    self:touchLayerRegister()
    self:getMoreEffect()
    self:updateMoreText()
    self:initItemData()
    return true
end

function DragonTowerSweepResultNew:initItemData()
    -- body
   
    self.rewardArray = {}
    if not self.v_data.layers then return end 
    self.LayerMax = self.v_data.layers and #self.v_data.layers or 0
    self.ui.m_pLabelLayerNum:setString(getLang("52512430", self.LayerMax))
    self.rewardArray = {}

        -- body
    local itemArray = {}
    for k,v in pairs(self.v_data.layers) do  
       if v.awards and  next(v.awards) ~= nil  then
            for m,n in pairs(v.awards) do 
                    local key = n.type .."_"..(n.value.id or n.value.itemId)
                    local num = n.value.num or n.value.rewardAdd
                    if  not  itemArray[key] then
                        itemArray[key] = {} 
                        itemArray[key].type =  n.type
                        itemArray[key].value = {}
                        itemArray[key].value.itemId = (n.value.id or n.value.itemId)
                        itemArray[key].value.count = tonumber(num) 

                    else 
                        itemArray[key].value.count = itemArray[key].value.count + tonumber(num) 
                    end
            end 
        end 

        if v.first and next(v.first) ~= nil  then
            for m,n in pairs(v.first) do 
                local key = n.type .."_"..(n.value.id or n.value.itemId)
                local num = n.value.num or n.value.rewardAdd
                if  not  itemArray[key] then
                    itemArray[key] = {} 
                    itemArray[key].type =  n.type
                    itemArray[key].value = {}
                    itemArray[key].value.itemId = (n.value.id or n.value.itemId)
                    itemArray[key].value.count = tonumber(num) 
                else
                    itemArray[key].value.count = itemArray[key].value.count + tonumber(num) 
                end
            end 
        end  
    end 
   
    if next(itemArray) ~= nil   then
        -- bod
        for k,v in pairs(itemArray) do
            -- body
            self.rewardArray[#self.rewardArray+1] = v
        end
    end
    
   -- dump(self.rewardArray,"self.rewardArray")
     
    -- for  i = 1 ,50 do 
    --       local _temp = {}
    --     _temp.type = "7"
    --     _temp.value = {}
    --     _temp.value.count = i
    --     _temp.value.itemId = "36011472"
      
    --     self.rewardArray[i] = _temp
    -- end 
    -- local _temp = {}
    -- _temp.type = "7"
    -- _temp.value = {}
    -- _temp.value.count = 3196
    -- _temp.value.itemId = "36011472"
    -- self.rewardArray = {}
    -- self.rewardArray[1] = _temp
 
    if #self.rewardArray == 1 then
        -- body
       local item =  DragonTowerSweepResultNewCell:create()
       item:refreshCell(self.rewardArray[1],self._isLuckyDay,self.eValue)

       local width = item:getContentSize().width
       local hegiht = item:getContentSize().height
       item:setPosition(cc.p(-width/2,-hegiht/2))
       self.ui.m_pNodeOneItemNode:removeAllChildren()
       self.ui.m_pNodeOneItemNode:addChild(item)

    elseif #self.rewardArray > 1 then
        
        self:initRewardTable()
    end
   
end

function DragonTowerSweepResultNew.create2( data,cityAssist )
    CCLoadSprite:call("loadDynamicResourceByName", "DragonTowerRewards_face")
	local view = DragonTowerSweepResultNew.new()
	Drequire("game.NewDragon.DragonTowerSweepResultNew_ui"):create(view, 5)
	if view:initView2( data,cityAssist ) then
		return view
	end
end

function DragonTowerSweepResultNew:initView2( data,cityAssist )
   
    self.v_data = data
	-- dump(self.v_data, 'DragonTowerSweepResultNew:initView2')
    if self.v_data == nil or self.v_data.layers == nil then
        return false
    end
     self.v_cityAssist = cityAssist

     self.ui.m_pNodeButtom:setVisible(false)

    self:touchLayerRegister()
    self:getMoreEffect()
    self:updateMoreText()
    self:initItemData()
    self:touchLayerRegister()
    
    if not self.delaySchedule then
		-- body
		local function func(dt)
			-- body
			if self.delaySchedule then
				-- body
                self:onClickBtnBack()
				cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.delaySchedule)
				self.delaySchedule = nil 
			end
		end
     
		self.delaySchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(func ,2, false)
    end 
    return true
end


function DragonTowerSweepResultNew:removeSchedule1( )
    if self.entryId1 then
        self:getScheduler():unscheduleScriptEntry(self.entryId1)
    end
    self.entryId1 = nil
end

function DragonTowerSweepResultNew:removeSchedule2( )
    if self.entryId2 then
        self:getScheduler():unscheduleScriptEntry(self.entryId2)
    end
    self.entryId2 = nil
end

-- 点击购买
function DragonTowerSweepResultNew:onClickBtnBuy()
	-- local _total = #self.v_data.layers
	-- if self.currentRewardCount ~= _total then
	-- 	self:addRewardsInTableView(_total)
	-- end
	MonthCardController.getInstance():monthCardOrders("MonthCardView")
end

-- 点击确定
function DragonTowerSweepResultNew:onClickBtnOk(  )
	PopupViewController:call("goBackPopupView")
end

-- 点击返回
function DragonTowerSweepResultNew:onClickBtnBack()
    PopupViewController:call("goBackPopupView")

    if self.v_cityAssist then
        CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
    end
end

function DragonTowerSweepResultNew:onEnter(  )
	Dprint("DragonTowerSweepResultNew:onEnter")
   -- self.ui.m_labelTitle:setString(getLang("169090"))	--169090=扫荡奖励
    
	-- registerScriptObserver(self, self.refresh, "DragonTowerSweepResultNew.refresh")
end

function DragonTowerSweepResultNew:onExit()
	--self:removeSchedule1()
    --self:removeSchedule2()
	-- unregisterScriptObserver(self, "DragonTowerSweepResultNew.refresh")
end


function  DragonTowerSweepResultNew:onControlButtonSure()
    -- body
    PopupViewController:call("goBackPopupView")
end

function DragonTowerSweepResultNew:initRewardTable()
	-- body

	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end


	local size = self.ui.m_pNodeList:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:reloadData()
    self.ui.m_pNodeList:addChild(self.m_tableView)
end

function DragonTowerSweepResultNew:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.rewardArray then return end
    
    local cell = tab:dequeueGrid()
    local itemData = self.rewardArray[luaIdx]
   
    if not cell then 
        cell = DragonTowerSweepResultNewCell:create() 
    end

    cell:refreshCell(itemData,self._isLuckyDay,self.eValue)
	
	return cell
end

function DragonTowerSweepResultNew:numberOfCellsInTableView()
    return math.ceil(#self.rewardArray / 5)
end

function DragonTowerSweepResultNew:numberOfGridsInCell()
    return 5
end

function DragonTowerSweepResultNew:gridSizeForTable()
    return 100 ,90
end
----------------------------

-- local DragonTowerSweepResultNewCell = class("DragonTowerSweepResultNewCell", function()
--     return cc.Layer:create()
-- end)

function DragonTowerSweepResultNewCell:create()
	local view = DragonTowerSweepResultNewCell.new()
	local ccbiName = "DragonTowerSweepResultNewCell"
    	utils.getExtendClass( "Template_ui" ):create(view,ccbiName..".ccbi",0,nil,true,{})
	if view:initNode() then return view end
end

function DragonTowerSweepResultNewCell:initNode()
    
     
    -- local touchLayer = cc.Layer:create()
	-- self:addChild(touchLayer)

	-- local function touchHandle( eventType, x, y )
	-- 	if eventType == "began" then
	-- 		return self:onTouchBegan(x, y)
	-- 	elseif eventType == "moved" then
		
	-- 	else
	-- 		self:onTouchEnded(x, y)
	-- 	end
	-- end
	-- touchLayer:registerScriptTouchHandler(touchHandle)
	-- touchLayer:setTouchEnabled(true)
	-- touchLayer:setSwallowsTouches(false)
    return true 
end 

function DragonTowerSweepResultNewCell:onTouchBegan(x, y) 
    
    if (isTouchInside(self.ui.m_pSprite2, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end

    return false
end 


function DragonTowerSweepResultNewCell:onTouchEnded(x, y)  
    
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
end

function DragonTowerSweepResultNewCell:refreshCell(info,isLuckday,eValue)
     
    self.ui.m_pNodeItemNode:removeAllChildren()
    self.ui.m_pNodeMore:removeAllChildren()
    local fBonus = 1
    if (isLuckday) then
        local _itemId = (info.id or info.itemId)
        local bonus = DragonTowerController:call("getInstance"):call("getLuckyDayBonus", _itemId)
        fBonus = tonumber(bonus) or 0
        if (fBonus < 1) then
            fBonus = 1
        end
    end
    
    local fAddition = eValue * fBonus;
    if (fAddition > 1) then
        local sAddition = atoi(fAddition);

        local addLabel = cc.LabelBMFont:create("x" .. sAddition, "pve_fnt_boss.fnt")
        addLabel:setScale(0.5)
        self.ui.m_pNodeMore:addChild(addLabel)
    end  
    info.txtBg = true
    LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_pNodeItemNode, 80, nil, self.ui.m_pLabelNum, nil, true,nil,{touchShowTime = 0.2})
end 

return DragonTowerSweepResultNew
