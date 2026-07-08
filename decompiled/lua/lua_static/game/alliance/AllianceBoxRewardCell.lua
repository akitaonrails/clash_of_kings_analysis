--联盟宝奖励CELL
local AllianceBoxRewardCell = class("AllianceBoxRewardCell", function()
    return cc.Layer:create()
end)

function AllianceBoxRewardCell:create()
    local view = AllianceBoxRewardCell.new()
    Drequire("game.alliance.AllianceBoxRewardCell_ui"):create(view, 1)
    self.actCtl = require("game.alliance.AllianceBoxRewardCtl").getInstance()
    if view:initView() then
        return view 
    end
end

function AllianceBoxRewardCell:ctor()
 
end

function AllianceBoxRewardCell:onEnter()
    
end

function AllianceBoxRewardCell:onExit()
    self:unscheduleTime()
end

function AllianceBoxRewardCell:initView()
    registerTouchHandler(self)
    self:setSwallowsTouches(true)

    self.ui.m_nodeTime:setVisible(false)
    self.ui.m_lblFrom1:setString(_lang_1("53142813", ""))
    self.ui.m_lblFrom2:setString(_lang_1("53142814", ""))
    self.ui.m_lblWhere1:setString("")
    self.ui.m_lblWhere1:setPositionX(self.ui.m_lblFrom1:getPositionX() + self.ui.m_lblFrom1:getContentSize().width)
    self.ui.m_lblWhere2:setString("")
    self.ui.m_lblWhere2:setPositionX(self.ui.m_lblFrom2:getPositionX() + self.ui.m_lblFrom2:getContentSize().width)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang("53142815"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDelete, getLang("53142817"))

    return true
end

function AllianceBoxRewardCell:onTouchBegan( x, y )
    self.touchPoint = ccp(x, y)
    if self.parent and not isTouchInside(self.parent, self.touchPoint) then
        return false
    end

	if isTouchInside(self.ui.m_nodeReward, x, y) then
		return true
	end
    return false
end

function AllianceBoxRewardCell:onTouchEnded( x, y )
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then 
        return 
    end
    
	if not isTouchInside(self.ui.m_nodeReward, x, y) then
		return
	end
	
    self:showRewardRateView()
end

function AllianceBoxRewardCell:refreshCell(info, idx)
    self.m_idx = idx
    self.rewardId = info.rewardId
    self.uid = info.uid
    self.type = info.type
    self.parent = info.parent

    --来自
    if string.isNilOrEmpty(info.fromName) then
        self.ui.m_lblWhere1:setString(getLang("53142823"))
    else
        self.ui.m_lblWhere1:setString(info.fromName)
    end

    --来源
    if self.type == "0" then
        if info.fromId then
            local monsterName = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", info.fromId, "name"))
            local monsterLv = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", info.fromId, "level")
            self.ui.m_lblWhere2:setString(_lang_2("53142825", monsterLv, monsterName))
        end
    else
        self.ui.m_lblWhere2:setString(getLang(info.giftName))
    end

    self.ui.m_nodeIconBg:removeAllChildren()
    self.ui.m_nodeIcon:removeAllChildren()
    self.ui.m_lblName:setString("")
    local toolInfo = ToolController:call("getToolInfoForLua", atoi(info.goodsId))
    if toolInfo then
        --名称
        local name = toolInfo:call("getName")
        self.ui.m_lblName:setString(name)
        
        --道具图标
        self.ui.m_nodeIcon:removeAllChildren()
        CCCommonUtilsForLua:createGoodsIcon(info.goodsId, self.ui.m_nodeIcon, cc.size(92, 92))
    end

    --领取倒计时
    self:unscheduleTime()
    self.leftTime = tonumber(info.expireTime)/1000 - getTimeStamp()
    if self.leftTime > 0 then
        self:updateTime(0)
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updateTime(dt)
            end, 1, false))
        self.ui.m_btnGet:setVisible(true)
        self.ui.m_btnDelete:setVisible(false)
        self.ui.m_layerBlack:setVisible(false)
        self.ui.m_nodeTime:setVisible(true)
    else
        self.ui.m_btnGet:setVisible(false)
        self.ui.m_btnDelete:setVisible(true)
        self.ui.m_layerBlack:setVisible(true)
        self.ui.m_nodeTime:setVisible(false)
    end
end

function AllianceBoxRewardCell:onBtnGetClick(pSender, event)
    self.actCtl:sendCmdGetReward(self.type, self.uid)
end

function AllianceBoxRewardCell:onBtnDeleteClick(pSender, event)
    self.actCtl:sendCmdDelete(self.type, self.uid)
end

function AllianceBoxRewardCell:showRewardRateView()
    if string.isNilOrEmpty(self.rewardId) then
        return
    end

    local rewardIds = {}
	local rewardIdData = {}
    table.insert(rewardIds, self.rewardId)

    for j = 1, #rewardIds do
        local rewardId = rewardIds[j]
        local rewardsData = GlobalData:call("getCachedRewardData", rewardId)
        if rewardsData then
            if not rewardIdData[j] then
                rewardIdData[j] = {}
                local rwdData = arrayToLuaTable(rewardsData)
                for k, v in pairs(rwdData) do
                    local itemId = v.value.id
                    v.color = self:getItemColor(itemId,tonumber(rwdData.type))
                    rewardIdData[j][#rewardIdData[j] + 1] = v
                end
            end
        end
    end
    
    local param = {
        title= "53142820",
        desc = "53142821",
        rewardIds = rewardIds,
        rewardIdData = rewardIdData,
        rateTitles = ""
    }
    local view = Drequire("game.CommonPopup.RewardRateView").create(param)
    PopupViewController:addPopupView(view)
end

function AllianceBoxRewardCell:getItemColor(itemId,rewardType)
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

function AllianceBoxRewardCell:unscheduleTime()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end 

function AllianceBoxRewardCell:updateTime(dt)
	if self.leftTime > 0 then
        self.ui.m_lblTime:setString(CC_SECTOA(self.leftTime))
	else
        self.ui.m_lblTime:setString(CC_SECTOA(0))
        self:unscheduleTime()
        self.ui.m_btnGet:setVisible(false)
        self.ui.m_btnDelete:setVisible(true)
        self.ui.m_nodeTime:setVisible(false)
        self.ui.m_layerBlack:setVisible(true)
	end
    self.leftTime = self.leftTime - 1
end

return AllianceBoxRewardCell
