local ActivityBox_v2 = class("ActivityBox_v2",cc.Layer)
local ShowTime_Handler = {}
function ActivityBox_v2.create(controlType)
    local pRet = ActivityBox_v2.new()
    if pRet:initActivityBox_v2(controlType) then
    	return pRet
    end
end

function ActivityBox_v2:initActivityBox_v2(controlType)
	local proxy = cc.CCBProxy:create()
	local ccbiUrl = "ccbi/ActivityBox_v3.ccbi"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end
    self:addChild(node)
    
    self.m_controlType = controlType
    self.activityArr = {}
    self.m_aniNode1 = cc.Node:create()
    self.m_aniNode:addChild(self.m_aniNode1)
    self.timeCount=0
    self.curAniIdx=1
    self:setData()
    self:showIcon(self.curAniIdx,1)
    self:runAction(cc.RepeatForever:create(cc.Sequence:create(cc.CallFunc:create(handler(self,self.onEnterFrame)),cc.DelayTime:create(1))))
    if self.m_controlType == 2 then
        self:changeAniIcon()
    end
    return true
end

function ActivityBox_v2:setData()
    self.activityArr = ActivityController.getInstance():getSortedActivityPageIds(self.m_controlType)
end

function ActivityBox_v2:onEnter()
end

function ActivityBox_v2:onExit()
end

function ActivityBox_v2:refreshGameTickStr()
    local curTime = GlobalData:call("getTimeStamp")
    
    local pstr = self.activityArr[self.curAniIdx]
    if not pstr then
        return
    end
    
    local info = ActivityController:call("getActPageInfo",pstr)
    if not info then
        return
    end
    
    local Obj = info:call("getCallActivityObj")

    local lastTime = 0
    if Obj then
        local stageobj = Obj:call("getCurActivityStageAndLeftTime")
        lastTime = stageobj.curStageLeftTime
    else
        lastTime = info:call("getEndTime") - curTime
    end
    
    if (lastTime>0) then
        self.m_timeLabel:setString(CC_SECTOA(lastTime))
    else
        self.m_timeLabel:setString(getLang("180085"))
    end

    local hd = ShowTime_Handler[pstr]
    local _ = hd and hd(self,info, Obj)
end

function ActivityBox_v2:onEnterFrame(dt)
    self:refreshGameTickStr()
    
    self.m_ani:stopAllActions()
    self:onAniEnd()
    self.timeCount = self.timeCount + 1
    if self.timeCount > 8 then
        self.timeCount = 0
        local scaleTo1 = cc.ScaleTo:create(0.4, 0,1)
        local scaleTo2 = cc.ScaleTo:create(0.4, 1,1)
        local func = cc.CallFunc:create(handler(self,self.changeAniIcon))
        local func2 = cc.CallFunc:create(handler(self,self.onAniEnd))
        self.m_ani:runAction(cc.Sequence:create(scaleTo1,func,scaleTo2,func2))
    end
end

function ActivityBox_v2:onTouchBegan(pTouch,pEvent)
    return false;
end

function ActivityBox_v2:onTouchEnded(pTouch, pEvent)
end

function ActivityBox_v2:onAniEnd()
    self.m_ani:setScaleX(1)
end

function ActivityBox_v2:changeAniIcon()
    self.curAniIdx = self.curAniIdx + 1
    if self.curAniIdx >= #self.activityArr then
        self.curAniIdx = 1
    end
    self:showIcon(self.curAniIdx,1)
    
    self:refreshGameTickStr()
end

function ActivityBox_v2:showIconWithFrame(sf)
    self.m_aniNode1:removeAllChildren()
    if (not sf) then
        CCLoadSprite:doResourceByCommonIndex(500, true)
        sf = CCLoadSprite:call("loadResource", "Ativity_iconLogo_1.png")
    end

    local bg = CCLoadSprite:call("createSprite","Common666_new_iconBg_BG.png")
    self.m_aniNode1:addChild(bg)
    local sprite = cc.Sprite:createWithSpriteFrame(sf)
    self.m_aniNode1:addChild(sprite)
    CCCommonUtilsForLua:setSpriteMaxSize(sprite, 80, false)
    sprite:setAnchorPoint(cc.p(0.5, 0))
    sprite:setPositionY(30)
    local size = cc.size(sprite:getContentSize().width * sprite:getScaleX(),sprite:getContentSize().height * sprite:getScaleY())

    bg:setPosition(cc.p(0, 30 + size.height * 0.5))
    self.m_aniNode1:setScale(1)
end

function ActivityBox_v2:showIcon(idx,node)
    local pstr = self.activityArr[self.curAniIdx]
    
    if (not pstr) then
        return
    end
    
    local info = ActivityController:call("getActPageInfo",pstr)
    if not info then
        info = ActivityPageController:getDailyPageInfo(pstr)
        if info then
            self:showIconWithFrame(info:getIconFrame())
            return
        end
    end
    if not info then
        return
    end

    self.m_aniNode1:setPositionY(0)

    local info_md5 = info:call("getMd5")


    if(not string.isNilOrEmpty(info_md5) and LuaController:call("getInstance"):call("checkValidActivity", info:call("getId"), info_md5)) then
        self.m_aniNode1:removeAllChildren()
        LuaController:call("getInstance"):call("showLuaActivityIconById",self.m_aniNode1,info:call("getId"))
        self.m_aniNode1:setScale(0.7)
    else
        local callObj = info:call("getCallActivityObj")
        if callObj then
            local sf = callObj:getIconFrame()
            self:showIconWithFrame(sf)
        elseif LuaController:call("getInstance"):call("isLuaEnvirReady") and LuaController:call("getInstance"):call("isLuaFilesValid") then
            self.m_aniNode1:removeAllChildren()
            LuaController:call("getInstance"):call("showLuaActivityIconById",self.m_aniNode1,"default")
            self.m_aniNode1:setScale(0.7)
            self.m_aniNode1:setPositionY(26)
        end
    end
end

function ActivityBox_v2:onTouchFunc()
    local newTypeCnt = #self.activityArr
    if (newTypeCnt>=1) then
        local pstr = self.activityArr[self.curAniIdx]
    
        if (pstr) then
            if (pstr == "9012501") then--累计充值
                if RepayController.getInstance():isBegin() then
                    if (CCCommonUtilsForLua:isFunOpenByKey("new_cumulative_recharge_UI")) then
                        RepayController.getInstance():fireEvent("RepayViewCreate")
                    else
                        -- PopupViewController:addPopupInView(RepayView::create());
                        CCCommonUtilsForLua:call("flyHint","", "", _lang("103073"));--103073=敬请期待
                    end
               	else
                    CCCommonUtilsForLua:call("flyHint","", "", _lang("103073"));--103073=敬请期待
                end
            -- elseif(pstr:_string == "9012503") then--新手累冲
            	
            --     if(NewerPurchaseController:call("getInstance"):call("isPurchaseGoldSwitchOpen") and NewerPurchaseController:call("getInstance"):call("getPurchaseRemainTime") > 0) then
            --         PopupViewController::getInstance():addPopupView(NewerPurchaseGoldView::create());
            --     else
            --         CCCommonUtils::flyHint("", "", _lang("103073"));--103073=敬请期待
            --     end
            -- elseif(pstr:_string == "9012506") then--今日特价
            --     if(GlobalData::shared():analyticID == "common"){
            --         return;
            --     }
            --     UIComponent::getInstance():onCancelMoveBuild();
            --     SoundController::sharedSound():playEffects(Music_Sfx_click_button);
            --     UIComponent::getInstance():showGoldBuyPanel(1);--type=1 今日特价
            else
            	local info = ActivityController:call("getActPageInfo",pstr)
                -- local info = ActivityController::getInstance():getActPageInfo(pstr:_string);
                if info then
                	local callObj = info:call("getCallActivityObj")
                    if callObj then
                        ActivityController.getInstance():shouActUIById(callObj:getProperty("id"))
                    else
                        if isCrossServerNow() then
                            LuaController:flyHint("", "", getLang("164891"))   --跨服状态,不能开启
                        end
                    end
                else
                    info = ActivityPageController:getDailyPageInfo(pstr)
                    if info and info.actPageHandler then
                        info.actPageHandler()
                    end
                end
            end
        end
    end
end

--节日狂欢特殊处理，显示重置时间
ShowTime_Handler["9012514"] = function ( self, pageInfo, Obj)
    if ConvertHappyFestivalContrllerInst:isOpenMultipleColumns() then
        local endTime = atoi(ConvertHappyFestivalContrllerInst.m_mallEndTime) / 1000
        local leftTime = endTime - getTimeStamp()
        if leftTime > 0 then
            self.m_timeLabel:setString(CC_SECTOA(leftTime))
        end
    end
end

return ActivityBox_v2