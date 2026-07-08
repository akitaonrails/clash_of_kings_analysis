-- 多奖励概率页带标题
-- local param = {
--     desc, -- 标题
--     rewardIds, -- 多组rewardId
--     rewardIdData, -- 多组rwdData
            -- rwdData =
            -- {
            --     {"value":{"id":"36004400","num":"1","rate":"4"},"type":"7"},
            --     {"value":{"id":"211929","num":"1","rate":"20"},"type":"7"},
            -- }
--     rateTitles, -- 对应的标题副标题 格式："标题,副标题|标题,副标题"
-- }
local RewardRateView = class("RewardRateView", function() return PopupBaseView:create() end)
local RewardRateCell = class('RewardRateCell', CCTableViewCell)
local Utils = Drequire('game.formationTrain.utils.Utils')

function RewardRateView.create(param)
    local view = RewardRateView.new()
    Drequire("game.CommonPopup.RewardRateView_ui"):create(view, 0)
    if view:initView(param) then return view end
end
 
function RewardRateView:initView(param)
    self.m_param = param
    self.m_rewardIds = param.rewardIds
    if param.title then
        self:setTitle(getLang(param.title))
    end
    local str = param.rateTitles or ""
    self.m_tiltes = {}
    if not string.isNilOrEmpty(str) then 
        self.m_tiltes = string.splitNSep(str,"|,")
    end
    self.leaderCount = param.leaderCount
    self.memberCount = param.memberCount
    -- 发起者每日特殊奖励限制次数
    self.specialReward = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "giant_griffin_gathering_opt", "k2") or 0
    -- 参与者每日奖励限制次数
    self.basicReward = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "giant_griffin_gathering_opt", "k3") or 0

    if param.basicReward then
        self.basicReward = param.basicReward
    end

    self:setDesc()
    self.v_data = {}
    if not self.m_tableView then
		self.m_tableView = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})
	end
    self:getRewardBack()
    
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    
    return true
end

function RewardRateView:setTitle(strTitle)
    self.ui.m_labelTitle:setString(strTitle)
end

function RewardRateView:setData()
    for i, rwdData in ipairs(self.m_rewardIdData) do
        for index, reward in ipairs(rwdData) do
            local sumRate = 0
            local num = atoi(reward.value.num)
            if reward.value and reward.value.rate and num>0 then
                sumRate = sumRate + atoi(reward.value.rate)
                if reward.rateSum then
                    sumRate = atoi(reward.rateSum)
                end
                reward.sumRate = sumRate
            end
        end
    end

    for idx,v in ipairs(self.m_rewardIdData or {}) do
        local tilteArr = self.m_tiltes[idx] or {}
        if tilteArr[1] then
            table.insert(self.v_data, {title = tilteArr[1]})
        end
        if tilteArr[2] then
            table.insert(self.v_data, {subtilte = tilteArr[2]})
        end
        
        rewards = self.m_rewardIdData[idx] or {}
        if self.m_param.sortfunc then
            table.sort(rewards, self.m_param.sortfunc)
        end
        for _,v2 in ipairs(rewards or {}) do
            local num = atoi(v2.value.num)
            if type(v2.value) == "string" then
                num = atoi(v2.value)
            end
            if num>0 then
                table.insert(self.v_data, v2)
            end
        end
    end
    self.m_tableView:reloadData()
end

function RewardRateView:gridAtIndex(tab, idx)
    local index = idx+1
	if index > #self.v_data then
		return 
	end
	local cell = tab:dequeueGrid()
    local itemdata = self.v_data[index]
    itemdata.leaderCount = self.leaderCount
    itemdata.memberCount = self.memberCount
    itemdata.specialReward = tonumber(self.specialReward) 
    itemdata.basicReward = tonumber(self.basicReward) 
    if not cell then 
        cell = RewardRateCell:create(itemdata, index) 
    else 
        cell:refreshCell(itemdata, index)
    end	
	return cell
end

function RewardRateView:numberOfCellsInTableView()
   return  #self.v_data
end

function RewardRateView:numberOfGridsInCell()
    return 1
end

function RewardRateView:gridSizeForTable(tab, idx)
    local cData = idx and self.v_data[idx+1] or {}
    if cData and cData.title then
        return 530,32
    elseif cData and cData.subtilte then
         return 530,40
    else
        return 530,85
    end
end

function RewardRateView:getRewardBack()
    if self.m_param.rewardIdData then
        self.m_rewardIdData = self.m_param.rewardIdData or {}
        self:setData()
        return
    end

	self.m_rewardIdData = {}
	local list = {}
	for j = 1, #self.m_rewardIds do
		local rewardId = self.m_rewardIds[j]
		if not string.isNilOrEmpty(rewardId) then
			local rewards1 = GlobalData:call("getCachedRewardData", rewardId)
			if not rewards1 then
				table.insert(list,rewardId)
			else
				if not self.m_rewardIdData[j] then
					self.m_rewardIdData[j] = {}
					local rwdData = arrayToLuaTable(rewards1)
					for k, v in pairs(rwdData) do
						local itemId = v.value.id
                        v.color = self:getItemColor(itemId,tonumber(rwdData.type))
						self.m_rewardIdData[j][#self.m_rewardIdData[j] + 1] = v
					end
				end
			end
		end
	end
    
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    else
        self:setData()
    end
end

function RewardRateView:getItemColor(itemId,rewardType)
    local tinfo = nil
    local color = 0
    if rewardType == RewardTypeConfig.R_EQUIP then
        tinfo = EquipmentController:call("getInstance"):call("getEquipInfoById", atoi(itemId)) 
        color =  atoi(tinfo:call("getColor")) 
	else
		tinfo = ToolController:call("getToolInfoByIdForLua", atoi(itemId))
    	color = atoi(tinfo:getProperty("color"))
    end
    return color
end

function RewardRateView:onEnter()
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function RewardRateView:onExit()
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function RewardRateView:onClickBtnClose()
    PopupViewController:call("removePopupView", self)
end

function RewardRateView:onTouchBegan(x, y)
    if touchInside(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function RewardRateView:onTouchMoved(x, y)
end

function RewardRateView:onTouchEnded(x, y)
    self:onClickBtnClose()
end

function RewardRateView:setDesc()
    local text = getLang(self.m_param.desc)
    local oriSize = self.ui.m_nodeList:getContentSize()
    local bgSize = self.ui.m_listBg:getContentSize()
    local newSize = oriSize
    local newbgSize = bgSize
    if string.isNilOrEmpty(text) then
        newSize = cc.size(oriSize.width, oriSize.height+60)
        newbgSize = cc.size(bgSize.width, oriSize.height+60)
        self.ui.m_listBg:setContentSize(newbgSize)
    end
	self.ui.m_desLabel:setString(text)
    local descSize = self.ui.m_desLabel:getContentSize()
    if descSize.height > 60 then
        local offsetY = descSize.height - 50
        newSize = cc.size(oriSize.width, oriSize.height-offsetY)
        newbgSize = cc.size(bgSize.width, oriSize.height-offsetY)
    end
    self.ui.m_nodeList:setContentSize(newSize)
    self.ui.m_listBg:setContentSize(newbgSize)
end

----------------- RewardRateCell start-----------------------
function RewardRateCell:create(data, idx)
    local cell = RewardRateCell:new()
	utils.getExtendClass( "Template_ui" ):create(cell,"RewardRateCell.ccbi",0,nil,true,nil)
	if cell:initCell(data,idx) then
		return cell
	end 
    return nil
end

function RewardRateCell:initCell(data, idx)
	self:refreshCell(data, idx)
    return true
end

function RewardRateCell:refreshCell(data, idx)
    self.m_data = data
	self.m_idx = idx
    local showTitle1 = not string.isNilOrEmpty(data.title)
    local showTitle2 = not string.isNilOrEmpty(data.subtilte)
    self.ui.m_nodeTitle1:setVisible(showTitle1)
    self.ui.m_nodeTitle2:setVisible(showTitle2)
    self.ui.m_nodeItem:setVisible(false)
	if showTitle1 then
        local str = getLang(data.title)
        if data.title == "53142852" then -- 发起者特殊奖励（剩余：{0}）
            local leaderCount = data.specialReward - data.leaderCount > 0 and data.specialReward - data.leaderCount or 0
            str = getLang(data.title,tostring(leaderCount))
        elseif data.title == "53142853" then -- 参与者奖励（剩余：{0}）
            local memberCount = data.basicReward - data.memberCount > 0 and data.basicReward - data.memberCount or 0
            str = getLang(data.title,tostring(memberCount))
        end
        self.ui.m_labelTitle1:setString(str)
    elseif showTitle2 then
        self.ui.m_labelTitle2:setString(getLang(data.subtilte))
    else
        self.ui.m_nodeItem:setVisible(true)
        self.ui.m_nodeItemIcon:removeAllChildren()
        local rateStr = ""
        local _name = ""
        local m_type = atoi(data.type)
        if m_type == RewardTypeConfig.R_WOOD or m_type == RewardTypeConfig.R_STONE or m_type == RewardTypeConfig.R_IRON or m_type == RewardTypeConfig.R_FOOD or m_type == RewardTypeConfig.R_SILVER or m_type == RewardTypeConfig.R_YINBI or m_type == RewardTypeConfig.R_SANDSTONE or m_type == RewardTypeConfig.R_CARBITE or m_type == RewardTypeConfig.R_MARBLE or m_type == RewardTypeConfig.R_GRANITE or m_type == RewardTypeConfig.R_LIMESTONE then
            local picName = CCCommonUtilsForLua:call("getResourceIconByType", m_type)
            local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", 2)
            local iconBg = CCLoadSprite:call("createSprite", bgPath)
            CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 60, true)	
            self.ui.m_nodeItemIcon:addChild(iconBg)
            local icon = CCLoadSprite:call("createSprite", picName)
            CCCommonUtilsForLua:setSpriteMaxSize(icon, 60, true)
            self.ui.m_nodeItemIcon:addChild(icon)
            self.ui.m_numLabel:setString("X"..CC_CMDITOA(tonumber(data.value)))
            _name = CCCommonUtilsForLua:call("getResourceNameByType", m_type)
            rateStr = string.format("%.0f%%", 100)
        else
            LibaoCommonFunc.createRewardItemInfo(data, self.ui.m_nodeItemIcon, 60, nil, self.ui.m_numLabel, nil, nil, true)
            _name = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", data.value.id, "name")
            if _name == "" then
                _name = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", data.value.id, "name")
            end
            _name = getLang(_name)
        end
        self.ui.m_labelName:setString(_name)
        
        if data.value.rate then
           local rate = (atoi(data.value.rate) / atoi(data.sumRate)) * 100
            if data.value.is_bide then
                rate = atoi(data.value.rate)
            end
            local flooro = math.floor(rate)
            local b = rate-flooro
            if b>0 then
                rateStr = string.format("%.2f%%", rate)
            else
                rateStr = string.format("%.0f%%", rate)
            end
        end
        self.ui.m_labelCount:setString(rateStr)
    end
end
----------------- RewardRateCell end-----------------------

return RewardRateView