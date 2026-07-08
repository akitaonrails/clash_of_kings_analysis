
--装扮宝箱大厅预览
local integrateSkinHall = class('integrateSkinHall', PopupBaseView)

function integrateSkinHall:ctor(isDisplay,index)
    self.index = index or 1
    self.display = isDisplay
    local viewSize = nil
    
    utils.getExtendClass( 'Template_ui' ):create(self,'integrateSkinHall.ccbi',0,nil,true,{"onRateHelp"})
    self:initView()
end

function integrateSkinHall:getMgrIns(  )
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.WelfareIntegrate.integrateSkinAct.integrateSkinActMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function integrateSkinHall:initView()
    self.ui.m_lbTimeDi:setVisible(false)
    self:registerTouchFuncs()
    self.ui.m_titleTxt:setString(self:getMgrIns():getObjName())
    self:parseLocalData()
    local fun = function()
        self:playCutscene()
    end
    runTimeDelayFunc(self, fun, 0.01)
    -- self:playCutscene()
end

function integrateSkinHall:parseLocalData()
    local data = self:getMgrIns():getLocalData()
    local bg = not string.isNilOrEmpty(data.hall_bg) and string.split(data.hall_bg,";") or {}
    self.m_bg = (bg[self.index] or bg[1] or "") .. ".png"

    -- data.hall_skin = "FieryAngel_face_cutscene"
    local skinName = not string.isNilOrEmpty(data.hall_skin) and string.split(data.hall_skin,";") or {}
    self.m_skinName = skinName[self.index] or skinName[1] or ""

    --data.hall_time = "5"
    -- local time = not string.isNilOrEmpty(data.hall_time) and string.split(data.hall_time,";") or {}
    -- self.m_time = tonumber(time[self.index] or 5)
end

function integrateSkinHall:playCutscene()
    self.ui.m_nodeDownload:setVisible(false)
    if self:checkSkinDownload() then
        self:setAni()
        local function playResult(event)
            
            if not event  then
                return
            end

            if event.animation ~= "start"  then
                return
            end

            --背景图
            local bgSF = CCLoadSprite:call("getSF", self.m_bg)
            self.ui.m_sprBG:setSpriteFrame(bgSF)

            local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(self.m_skinName)
            self.ui.m_nodeAvatar:addChild(avatarShow)
            local anims = avatarShow.acitonData
            local animtime = anims and anims[1].animationObj:call("getAnimationDuration", anims[1].actionName) or 5
            self:doAction(animtime)

            local ani_a = utils.createSpine( "hallDoor_fire_A","animation")
            if ani_a then
                self.ui.m_nodeAni_front:addChild(ani_a)
                ani_a:setAnimation(0, "animation", false)
            end
            local ani_b = utils.createSpine( "hallDoor_fire_B","animation")
            if ani_b then
                self.ui.m_nodeAni_front:addChild(ani_b)
                ani_b:setAnimation(0, "animation", false)
            end
            ani_a:setScaleX(1.25)
            ani_b:setScaleX(1.25)
            ani_a:setScaleY(1.5)
            ani_b:setScaleY(1.5)
        end
        -- runTimeDelayFunc(self, playResult, 47/30)
        self.ani:registerSpineEventHandler(playResult, spEventType.SP_ANIMATION_EVENT)
    else
        self.ui.m_nodeDownload:setVisible(true)
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:updateTime()
        end, 1, false))

        local fade_out = cc.FadeOut:create(1)
        local fade_in = cc.FadeIn:create(1)
        local seq = cc.Sequence:create(fade_out, fade_in)
        local action = cc.RepeatForever:create(seq)
        self.ui.m_downloadSpr:runAction(action)
    end
end

function integrateSkinHall:setAni()
    --播动画
    if not self.ani then
        self.ani = utils.createSpine( "hallDoor","start")
        if self.ani then
           self.ui.m_nodeAni:addChild(self.ani)
        end
    end
    if self.ani then
        self.ani:setAnimation(0, "start", false)
    end
end
function integrateSkinHall:doAction(time)
    -- local size = self:getContentSize()
    -- local action = cc.MoveTo:create(0.2,ccp(size.width/2,size.height/2))
    -- self.ui.m_nodeAvatar:runAction(action)
    if self.display then
        local function playResult()
            self:closeSelf()
        end
        runTimeDelayFunc(self, playResult, time)
    end
end

function integrateSkinHall:onRateHelp( pSender )
    if utils.delayClickBtn(pSender,1) then
        return
    end
    utils.showHelp( getLang('9461401'),getLang('9711730') )
end

function integrateSkinHall:updateTime(dt)
    if self:checkSkinDownload() then
        self:tryClearSchedule()
        self.ui.m_downloadSpr:stopAllActions()
        self:playCutscene()
    end
end

function integrateSkinHall:getavatarScale()
    -- 与策划讨论，默认值设为0.6
    local para1 = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "para1")
    return not string.isNilOrEmpty(para1) and tonumber(para1) or 0.6
end

function integrateSkinHall:onTouchBegan( x,y )
	if  isTouchInside(self.ui.m_touchNode,x,y) then
		return true
	end
	return false
end

function integrateSkinHall:onTouchMoved(x, y)

end

function integrateSkinHall:onTouchEnded( x,y )
	if  isTouchInside(self.ui.m_touchNode,x,y) then
        CCSafeNotificationCenter:postNotification("integrateSkinHall_close")
		self:closeSelf()
	end
end

function integrateSkinHall:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function integrateSkinHall:onCleanup()
    self:tryClearSchedule()
end

function integrateSkinHall:tryClearSchedule()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function integrateSkinHall:checkSkinDownload()
    return not string.isNilOrEmpty(self.m_skinName) and AvatarController:getInstance():checkSkinExit(self.m_skinName)
end
return integrateSkinHall