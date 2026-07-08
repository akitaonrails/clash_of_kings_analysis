local m_dragonCaveCtl = require("game.FestivalActivities.FestivalActivitiesDragonGoldController").getInstance()

local FestivalActivitiesDragonGoldCell = class("FestivalActivitiesDragonGoldCell", function()
    return cc.Layer:create()
end)

FestivalActivitiesDragonGoldCell.__index = FestivalActivitiesDragonGoldCell
local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesDragonGoldCell_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
    default_ccb_ui = "game.FestivalActivities.FestivalActivitiesDragonGoldCell_v2_ui"
end
function FestivalActivitiesDragonGoldCell:create(idx)
    local ret = FestivalActivitiesDragonGoldCell.new()
    Drequire(default_ccb_ui):create(ret)
    return ret
end

function FestivalActivitiesDragonGoldCell:refreshCell(info , idx)
    if nil == info or not info.type then 
        return
    end
	self.m_info = info
    self.actId = self.m_info.activityId
    dump(self.m_info , "FestivalActivitiesDragonGoldCell:refreshCell "..idx)
    self.m_showNode = nil
    self.m_idx = idx
    self.ui.m_goldActionNode:removeAllChildren()
    if info.type == "wish" then
    	self.m_showNode = self.ui.node_wish
    	self.ui.node_wish:setVisible(true)
    	self.ui.node_progress2:setVisible(false)
    	self.ui.node_progress1:setVisible(false)
	elseif info.type == "pro1" then
    	self.m_showNode = self.ui.node_progress1
    	self.ui.node_wish:setVisible(false)
    	self.ui.node_progress2:setVisible(false)
    	self.ui.node_progress1:setVisible(true)
	elseif info.type == "pro2" then
    	self.m_showNode = self.ui.node_progress2
    	self.ui.node_wish:setVisible(false)
    	self.ui.node_progress2:setVisible(true)
    	self.ui.node_progress1:setVisible(false)
    end
    if nil == self.m_showNode then
    	return 
    end
    self:updateUI()
end

function FestivalActivitiesDragonGoldCell:updateWish( )
    if self.m_info.data and self.m_info.data.poolNum then
        self.m_showNode:getChildByTag(2):setString(self.m_info.data.poolNum) 
        if self.m_info.data.addGoldNum and tonumber(self.m_info.data.addGoldNum) > 0 then
            -- 金币特效
            local tempAddGoldNum = self.m_info.data.addGoldNum
            self.m_info.data.addGoldNum = 0
            local tempBtn = self.ui.btn_wish
            local tempNode = self.ui.m_goldActionNode
            local callfun0 = cc.CallFunc:create(function()
                SoundController:call("playEffects", "daily_active_effect")
                local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
                local json = rootPath .. "jinbi_luo_V1.json"
                local atlas = rootPath .. "sk_jin_bi.atlas"
                tempNode:removeAllChildren()
                tempNode:setVisible(true)
                if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
                    local animationObj = IFSkeletonAnimation:call("create", json, atlas)
                    if animationObj then
                        animationObj:setAnimation(0, "animation", false)
                        animationObj:setScale(0.5)
                        tempNode:addChild(animationObj)
                    end
                end
            end)

            local delayTime = cc.DelayTime:create(1)

            local callfun1 = cc.CallFunc:create(function()
                tempNode:setVisible(false)
                tempBtn:setEnabled(true)
                YesNoDialog:call("show", getLang("4249866" , tempAddGoldNum)) -- 4249866=恭喜您获得了金币：{0}
            end)
            self:runAction(cc.Sequence:create(callfun0, delayTime, callfun1))
        end
    end
    self.m_showNode:getChildByTag(4):setString(self:getItemCount(214518))
    self.m_showNode:getChildByTag(6):setPositionX(self.m_showNode:getChildByTag(4):getPositionX() + self.m_showNode:getChildByTag(4):getContentSize().width + 5)
end

function FestivalActivitiesDragonGoldCell:onEnter()
    Dprint("FestivalActivitiesDragonGoldCell:onEnter")
    local function callback(ref)
        local tbl = dictToLuaTable(ref)
        if tbl.activityId == self.actId and self.m_idx == 0 then
            local info = m_dragonCaveCtl:getData(self.actId)
            if info and info[1] then
                self.m_info = info[1]
                self:updateWish()
            end
        end
    end
    local handler = self:registerHandler(callback)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_WISH")

    local function callback1(ref)
        local tbl = dictToLuaTable(ref)
        if tbl.activityId == self.actId and self.m_idx == 0 then
            local info = m_dragonCaveCtl:getData(self.actId)
            if info and info[1] then
                self.m_info = info[1]
                self:updateUI()
            end
        end
    end
    local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_FESTIVAL_ACTIVITIES_REWARD")
end

function FestivalActivitiesDragonGoldCell:onExit()
    Dprint("FestivalActivitiesDragonGoldCell:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_WISH")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_REWARD")
end

function FestivalActivitiesDragonGoldCell:onTouchBegan(x, y)

end

function FestivalActivitiesDragonGoldCell:onTouchEnded(x, y)

end

function FestivalActivitiesDragonGoldCell:getItemCount(itemId)
	local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
	if tinfo then
		return tinfo:call("getCNT")
	end
	return 0
end

function FestivalActivitiesDragonGoldCell:updateUI()
    Dprint("FestivalActivitiesDragonGoldCell:updateUI ")
    if self.m_info.type == "wish" then
        -- 许愿信息
        self.m_showNode:getChildByTag(1):setString(getLang("110218")) -- 110218=剩余金币
        self.m_showNode:getChildByTag(3):setString(getLang("4249865")) -- 4249865=我的次数:{0}
        self.m_showNode:getChildByTag(5):setString(getLang("4249876")) -- 4249876=许愿
        self:updateWish()
    else
        --进度条1
        if self.m_info.data and #self.m_info.data > 0 then
            local view = Drequire("game.CommonPopup.CommonProgressView").create(self.m_info.data)
            if view then
                self.m_showNode:getChildByTag(4):removeAllChildren()
                self.m_showNode:getChildByTag(4):addChild(view)
            end
        end
        if self.m_info.type == "pro1" then
            self.m_showNode:getChildByTag(3):setString(getLang("4249871")) -- 4249871=报名 
            self.m_showNode:getChildByTag(5):setString(getLang("4249869", self.m_info.process_num)) -- 4249869=每周1-周3可报名巨龙战役\n当前报名人数：{0}
            self.m_showNode:getChildByTag(1):setString(getLang("4249872")) -- 4249872=报名巨龙战役
        elseif self.m_info.type == "pro2" then
            self.m_showNode:getChildByTag(3):setString(getLang("4249874")) -- 4249874=参赛
            self.m_showNode:getChildByTag(5):setString(getLang("4249870", self.m_info.process_num)) -- 4249870=每周6可参与巨龙战役\n当前参赛人数：{0}
            self.m_showNode:getChildByTag(1):setString(getLang("4249873")) -- 4249873=参加巨龙战役
        end
    end
end

function FestivalActivitiesDragonGoldCell:onWishClick(  )
    if self:getItemCount(214518) > 0 then
        self.ui.btn_wish:setEnabled(false)
        m_dragonCaveCtl:reqWish(self.m_info.activityId)
        
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249867")) -- 4249867=您的许愿道具不足，领取报名和参加巨龙战役的宝箱活动许愿道具
    end
end

function FestivalActivitiesDragonGoldCell:onJump1Click(  )
    self:onJumpClick()
end

function FestivalActivitiesDragonGoldCell:onJump2Click(  )
    self:onJumpClick()
end

function FestivalActivitiesDragonGoldCell:onJumpClick(  )
    PopupViewController:call("removeAllPopupView")
    require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance():showView()
end

return FestivalActivitiesDragonGoldCell