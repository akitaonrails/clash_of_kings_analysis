-- @Author:fenghaibin 
-- @Date: 2020-11-13
-- @Description: 通用广告节点
local LuaAdController = require("game.controller.LuaAdController").getInstance()
local commonAdNode = class("commonAdNode", function()
    return cc.Layer:create() 
end)
commonAdNode.__index = commonAdNode

function commonAdNode:create(adType, cb)
    local view = commonAdNode.new()
    utils.getExtendClass( "Template_ui" ):create(view, "commonAdNode.ccbi", 0, nil, true,
    {"onClickBtnAd"})
	if view:initView(adType, cb) then 
    	return view 
    end
end

function commonAdNode:onCleanup()
    if self.m_adSchedule then
		self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
	end
end

function commonAdNode:initView(adType, cb)
    -- registerTouchHandler(self)
    self.ui.m_nodeAd:setVisible(false)
    self.adType = adType
	LuaAdController:initAd(adType)
    LuaAdController:getData({adType})
    if cb then
        LuaAdController:initTypViewMgr(adType, cb)
    else
		local function callback( )
			local adInfo = LuaAdController:getDataByTypes(adType)
			local isShowRwd = adInfo and adInfo.showReward == '1' and true or false
			require("game.command.LuaAdCommand"):reqADGoods(adType, isShowRwd)
        end
        LuaAdController:initTypViewMgr(adType, callback)
    end

    self:refresh()
    return true
end

function commonAdNode:onEnter()
	registerScriptObserver(self, self.refresh, 'msg.getAdReward.refresh')
	registerScriptObserver(self, self.refresh, "LuaAdController:adsFinishPreload")
end

function commonAdNode:onExit()
	unregisterScriptObserver(self, 'msg.getAdReward.refresh')
	unregisterScriptObserver(self, "LuaAdController:adsFinishPreload")
end

function commonAdNode:refresh()
    -- 刷新广告
	local _isCanPlay = LuaAdController:isCanPlay(self.adType)
	if _isCanPlay then
		if self.m_adSchedule then
			self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
		end
		self:updateAd()
		self.m_adSchedule = self:getScheduler():scheduleScriptFunc(function(dt) 
			if self.updateAd then
				self:updateAd() 
			end
		end, 1, false)
	end
end

-- 更新广告倒计时
function commonAdNode:updateAd()
	local _offset = LuaAdController:getNextAdStamp() - getTimeStamp()
    local adInfo = LuaAdController:getDataByTypes(self.adType)
	if adInfo and adInfo.open > 0 and adInfo.cur < adInfo.max then
		self.ui.m_nodeAd:setVisible(true)
		if not self.m_inTen then 
			self.ui.m_btnAd:setEnabled(_offset <= 0)
		else
			self.ui.m_btnAd:setEnabled(false)
		end
		if _offset > 0 then
			self.ui.m_labelAd:setString(format_time(_offset))
		else
			self.ui.m_labelAd:setString(string.format('%d/%d', adInfo.max - adInfo.cur, adInfo.max))
		end
	else
		self.ui.m_nodeAd:setVisible(false)
	end

	if self.ui.m_nodeAd:isVisible() == false then
		if self.m_adSchedule then
			self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
		end
	end
end

--播放视频广告
function commonAdNode:onClickBtnAd()
    -- LuaAdController:callback( self.adType )
    local adInfo = LuaAdController:getDataByTypes(self.adType)
    if adInfo.previewReward == '1' then
        local info = { 
            type = self.adType,
            rewardId = LuaAdController:getCurRewardId(adInfo), 
            curTime = adInfo.cur, 
            maxTime = adInfo.max, 
            nextAdStamp = LuaAdController:getNextAdStamp()
        }
        local view = Drequire("game.CommonPopup.ADRwdShowView"):create(info)
        PopupViewController:addPopupView(view)
    else
		local view = Drequire("game.CommonPopup.commonAdView"):create(self.adType)
    	PopupViewController:addPopupView(view)
        --LuaAdController:playVideo(self.adType)
    end
end

return commonAdNode