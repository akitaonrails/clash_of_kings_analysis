DragonTowerRewardsView = class("DragonTowerRewardsView",
	function()
        return PopupBaseView:create()
    end
)
DragonTowerRewardsView.__index = DragonTowerRewardsView

local CELL_HEIGHT = 70

function DragonTowerRewardsView:create(param)

	CCLoadSprite:call("loadDynamicResourceByName", "DragonTowerRewards_face")
    local view = DragonTowerRewardsView.new()
    Drequire("game.dragonTower.DragonTowerRewardsView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    else
    	return nil
    end
end


function  DragonTowerRewardsView:updateRewardView(layerNum)
	-- body
     
	layerNum = layerNum < 1 and 1 or layerNum
	
     self.level = layerNum
	 self.ui.m_LayerNum:setString(getLang("52512418", layerNum))
	 local  layerId = tonumber(layerNum)
     
	
	 if not self.XMLData[layerId] then
		-- body
		return 
	 end

     local  data = self.XMLData[layerId].data
      
	 dump(data,"updateRewardView")

	 local atk_data_easy = self:GetRewardsList(data.easy_reward)
	 local atk_data_hard = self:GetRewardsList(data.hard_reward)
	 local atk_data_medium = self:GetRewardsList(data.medium_reward)
     
	 if next(atk_data_easy) ~= nil then
		-- body
		LibaoCommonFunc.createRewardItemInfo(atk_data_easy[1], self.ui.spriteItemEasy, CELL_HEIGHT, nil, self.ui.LableItemEasy, nil, true)

	 end
     
	 dump(atk_data_hard,"atk_data_hard")

	 if next(atk_data_hard) ~= nil then
		-- body
		LibaoCommonFunc.createRewardItemInfo(atk_data_hard[1], self.ui.spriteItemHard, CELL_HEIGHT, nil, self.ui.LableItemHard, nil, true)
	 end
	 
	 if next(atk_data_medium) ~= nil then
		-- body
		LibaoCommonFunc.createRewardItemInfo(atk_data_medium[1], self.ui.spriteItemMid, CELL_HEIGHT, nil, self.ui.LableItemMid, nil, true)
	 end
	 
	 
	 local first_data_easy = self:GetRewardsList(data.easy_first_reward)
	 local first_data_hard = self:GetRewardsList(data.hard_first_reward)
	 local first_data_medium = self:GetRewardsList(data.medium_first_reward)
     

	 if next(first_data_easy)  ~= nil then
		-- body
		LibaoCommonFunc.createRewardItemInfo(first_data_easy[1], self.ui.KillSpriteItemEasy, CELL_HEIGHT, nil, self.ui.KillLableItemEasy, nil, true)

	 end

	 if next(first_data_hard)  ~= nil then
		-- body
		LibaoCommonFunc.createRewardItemInfo(first_data_hard[1], self.ui.KillSpriteItemHard, CELL_HEIGHT, nil, self.ui.KillLableItemHard, nil, true)
	 end
	 
	 if next(first_data_medium) ~= nil then
		-- body
		LibaoCommonFunc.createRewardItemInfo(first_data_medium[1], self.ui.KillSpriteItemMid, CELL_HEIGHT, nil, self.ui.KillLableItemMid, nil, true)
	 end

    if layerId % 5 == 0 then
   --if true then
		
		self.ui.m_pNodeMoreView:setVisible(true)
		self.ui.m_pLabelNoMore:setVisible(false)
		local spe_easy = self:GetRewardsList(data.easy_layer_reward)
		local spe_hard = self:GetRewardsList(data.hard_layer_reward)
		local spe_medium = self:GetRewardsList(data.medium_layer_reward) 
        
		if next(spe_hard) ~= nil  then
			-- body
			LibaoCommonFunc.createRewardItemInfo(spe_hard[1], self.ui.LayerSpriteItemHard, CELL_HEIGHT, nil, self.ui.LayerLableItemHard, nil, true)
		end
		
		if next(spe_medium) ~= nil  then
			-- body
			LibaoCommonFunc.createRewardItemInfo(spe_medium[1], self.ui.LayerSpriteItemMid, CELL_HEIGHT, nil, self.ui.LayerLableItemMid, nil, true)
		end
         
		if next(spe_easy) ~= nil  then
			-- body
			LibaoCommonFunc.createRewardItemInfo(spe_easy[1], self.ui.LayerSpriteItemEasy, CELL_HEIGHT, nil, self.ui.LayerLableItemEasy, nil, true)
		end
		
		
	else 
		self.ui.m_pLabelNoMore:setVisible(true)
		self.ui.m_pNodeMoreView:setVisible(false)
	end
     
	
	

	

	-- dump(atk_data_easy,"atk_data_easy")
end

function DragonTowerRewardsView:updateNextTime(dt)
	-- body
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		self.ui.killRestLable:setString(getLang("52512426", CC_SECTOA(self.m_leftTime)))
		self.ui.MoreRestLable:setString(getLang("52512426", CC_SECTOA(self.m_leftTime)))
	end

	
	if self.m_leftTime <= 0 then
		
			local now = getWorldTime()
			
			if  now <  tonumber(self.nextTime)  then -- 进行中
				self.m_leftTime = tonumber(self.nextTime) - now
				self.ui.killRestLable:setString(getLang("52512426", CC_SECTOA(self.m_leftTime)))
		        self.ui.MoreRestLable:setString(getLang("52512426", CC_SECTOA(self.m_leftTime)))
			else
			
				self.ui.killRestLable:setVisible(false)
		        self.ui.MoreRestLable:setVisible(false)
				self:closeSchedule()
			end
	end

end

function DragonTowerRewardsView:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function DragonTowerRewardsView:initView(param)

	self:initLayerRewardData()
	if nil ~= param then
		self.level = param:valueForKey("tower"):intValue() - 1
	else
		return false
	end


	local nextTime =  DragonTowerController:call("getInstance"):getProperty("nextWeekResetTime")

	if nextTime and (tonumber(nextTime))  then
		-- body
		self.nextTime = tonumber(nextTime) /1000
		if not self.v_scheduleId  then

			self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateNextTime(dt) end, 1, false)
			--self:updateTime(dt)
		end

		
	else 
		self.ui.killRestLable:setVisible(false)
		self.ui.MoreRestLable:setVisible(false)
	end

	self:updateRewardView(self.level)
   
	self.ui.m_pTableViewLayer:setViewSize(cc.size(120,250))
	self.ui:setTableViewDataSource("m_pTableViewLayer",self.layerNameTable)
     
	self.isTableVIewOpen = false
	--self.ui.m_pTableViewLayer:setAnchorPoint(cc.p(0.5,1))
	
	self.ui.m_pTableViewLayer:setPosition(cc.p(0,0))
    return true
end

function DragonTowerRewardsView:GetRewardsList(itemId)
    local table = arrayToLuaTable(GlobalData:call("getCachedRewardData", itemId))
    return table
end

function DragonTowerRewardsView:initLayerRewardData()

	self.XMLData = DragonTowerRewardsController.getInstance():getRewardsXMLDataInfo()
    
	self.layerNameTable = {}
	for i = 1 , #self.XMLData do 

		self.layerNameTable[#self.layerNameTable +1] = i 
	end  
end 


function DragonTowerRewardsView:onTouchBegan(x, y)
	
end

function DragonTowerRewardsView:onTouchMoved(x, y)

end

function DragonTowerRewardsView:onTouchEnded(x, y)

end

function DragonTowerRewardsView:onEnter()
	gNotifierCenter:listen("CHOSE_LAYER_UPDATE", self.updateview, self)
end


function DragonTowerRewardsView:onExit()
	self:closeSchedule()
	gNotifierCenter:ignore("CHOSE_LAYER_UPDATE", self.updateview, self)
end

function DragonTowerRewardsView:updateview(param)
	-- body
    
	local action = cc.Sequence:create(cc.ScaleTo:create(0.1,1,0), cc.CallFunc:create(function ()
		self.ui.m_pLayerTableView:setScaleY(0)
		self.isTableVIewOpen = false
	end))
	self.ui.m_pLayerTableView:runAction(action) 

	self:updateRewardView(param.num)
end
function DragonTowerRewardsView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function DragonTowerRewardsView:onChoiceLayer()
	Dprint("onChoiceLayer")
   
	if not self.isTableVIewOpen then
		local action = cc.Sequence:create(cc.ScaleTo:create(0.1,1,1), cc.CallFunc:create(function ()
			
			self.ui.m_pLayerTableView:setScaleY(1)
			self.isTableVIewOpen = true 
		end))
		self.ui.m_pLayerTableView:runAction(action) 
	else 
		local action = cc.Sequence:create(cc.ScaleTo:create(0.1,1,0), cc.CallFunc:create(function ()
			self.ui.m_pLayerTableView:setScaleY(0)
			self.isTableVIewOpen = false
		end))
		self.ui.m_pLayerTableView:runAction(action) 
	end 
	
end

return DragonTowerRewardsView