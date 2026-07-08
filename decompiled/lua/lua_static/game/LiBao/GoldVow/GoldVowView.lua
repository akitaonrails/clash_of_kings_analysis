local GoldVowView = class("GoldVowView", 
    function() 
        return PopupBaseView:create()
    end
)
GoldVowView.__index = GoldVowView

function GoldVowView:create()
    -- body
    local view = GoldVowView.new()
    -- view:setTitleName(getLang("9401189"))   --9401189=金币许愿池
    Drequire("game.LiBao.GoldVow.GoldVowView_ui"):create(view, 8)
    if view:initView() then
        return view
    end
end

function GoldVowView:initView()
    -- 初始化数据
    self:registerTouchFuncs()
    self.ui.m_investLabel:setString(getLang("180118"))
    self.ui.m_detailLabel:setString(getLang("9401190"))     --9401190=投入指定金币即可获得110%~130%的反馈！快来参与吧！
    self.ui.m_surplusLabel:setString(getLang("146333"))     --146333=剩余次数：
    CCLoadSprite:call("loadDynamicResourceByName", "manual")
    -- self:setTitleName(getLang("9401189"))
    local icon = "gold_vow_bg.png"
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(icon)
    local scaleY = 1
    if not sf then
        sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("daily_activity_1.png")
        scaleY = 2.5
    end
    if sf then
        self.ui.m_picSprite:setSpriteFrame(sf)
        self.ui.m_picSprite:setScaleY(scaleY)
    end
    if self:initViewData() then

    else
        return false
    end
    return true 
end

function GoldVowView:onEnter()
    -- dump("GoldVowView:onEnter() ~~~~~~~~~~~~~~~~ ")
    self:setTitleName(getLang("9401189"))   --9401189=金币许愿池
    UIComponent:call("getInstance"):call("showPopupView",8)
    registerScriptObserver(self, self.onGetWishResult, GoldVowController.getWishKey)
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function GoldVowView:onExit()
    -- dump("GoldVowView:onExit() ~~~~~~~~~~~~~~~~ ")
    unregisterScriptObserver(self, GoldVowController.getWishKey)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end


function GoldVowView:onTouchBegan(x, y)
    -- dump("GoldVowView:onTouchBegan ~~~~~~~~~~")
    return true
end

function GoldVowView:onTouchMoved(x, y)
    -- dump("GoldVowView:onTouchMoved ~~~~~~~~~~")
end

function GoldVowView:onTouchEnded(x, y)
    -- dump("GoldVowView:onTouchEnded ~~~~~~~~~~")
end

function GoldVowView:onGetWishResult()
    -- dump(" getcallback data")
    self:initView()
    if self.m_data.addGold then
        self.ui.m_animNode:removeAllChildren()
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local skin_file = rootPath.."sk_goldVow_anim.atlas"--"LiBao_sh_test.lua"--
        local skin_json = rootPath.."skinparticle/goldVow_anim.json"
        -- dump("dVowView:onGetWishResult is: ")
        if cc.FileUtils:getInstance():isFileExist(skin_json) then
            local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
            dump("FileExist animationObj is: "..tostring(animationObj))
            if animationObj then
                self.ui.m_animNode:addChild(animationObj)
                animationObj:setAnimation(0, "animation", false)
                animationObj:setContentSize(cc.size(99999, 99999))
                -- animationObj:setPosition(cc.p(320, 100))
                local function CallBack(event)
                    dump(event, " CallBack ")
                    local sc = cc.ScaleTo:create(0.2, 0.05)
                    local moveTo2 = cc.MoveBy:create(0.2, cc.p(320, 560))
                    local spawn = cc.Spawn:create(sc, moveTo2)
                    local rmv = cc.RemoveSelf:create()
                    self.animationObj:runAction(cc.Sequence:create(spawn, rmv))
                    self.ui.m_investButton:setEnabled(true)
                end
                animationObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
                self.animationObj = animationObj
                self.ui.m_investButton:setEnabled(false)
            end
        end

        local addLabel = cc.LabelBMFont:create("+"..self.m_data.addGold, "pve_fnt_boss.fnt")
        if (addLabel ~= nil) then
            self.ui.m_animNode:addChild(addLabel)
            addLabel:setPositionY(250)
            addLabel:setOpacity(0)
            local delatTime1 = cc.DelayTime:create(0.25)
            local function laFunc()
                self:EndHintAnim1()
            end
            local funcall1= cc.CallFunc:create(laFunc)
            addLabel:setScale(5)
            addLabel:runAction(cc.Sequence:create(delatTime1,funcall1))
            self.m_HintSpr = addLabel
        end

    end
end

function GoldVowView:EndHintAnim1()
    if(self.m_HintSpr) then
        self.m_HintSpr:stopAllActions()
        self.m_HintSpr:setOpacity(255)
        local function laFunc()
            self:EndHintAnim() 
        end
        local funcall1= cc.CallFunc:create(laFunc)
        local delatTime1 = cc.DelayTime:create(1.1) --CCActionInterval
        local iconRotate1 = cc.ScaleTo:create(0.2, 2)
        self.m_HintSpr:runAction(cc.Sequence:create(iconRotate1,delatTime1,funcall1))
    end
end

function GoldVowView:EndHintAnim()
    local delatTime1 = cc.DelayTime:create(0.05)
    local function laFunc()
        -- self:addShakeAnim()
    end
    local funcall1= cc.CallFunc:create(laFunc)
    if (self.m_HintSpr ~= nil) then
        self.m_HintSpr:stopAllActions()
        self.m_HintSpr:runAction(cc.Sequence:create(delatTime1,funcall1,cc.FadeOut:create(0.1)))
    end
end

function GoldVowView:update(dt)
    local curTime = getTimeStamp()
    if self.m_data.endTime > curTime then
        self.ui.m_timeNumLabel:setString(format_time(self.m_data.endTime - curTime))
        self.ui.m_timeLabel:setString(getLang("108659"))
    else
        self.ui.m_timeNumLabel:setString("")
        self.ui.m_timeLabel:setString(getLang("9401191"))
    end
    local width1 = self.ui.m_timeLabel:getContentSize().width
    local width2 = self.ui.m_timeNumLabel:getContentSize().width
    local offset = width1 - (width1 + width2)*0.5
    self.ui.m_surplusLabel:setPositionX(offset-1)
    self.ui.m_surplusNumLabel:setPositionX(offset+1)
end

function GoldVowView:initViewData()
    self.m_data = GoldVowController:getDataInfo()
    if self.m_data == nil then
        return false
    end

    local curLevel = tonumber(self.m_data.wished)+1
    self.m_curLevel = curLevel

    self.ui.m_timeLabel:setString(getLang("108659"))
    self.ui.m_surplusNumLabel:setString(self.m_data.remain)
    local width1 = self.ui.m_surplusLabel:getContentSize().width
    local width2 = self.ui.m_surplusNumLabel:getContentSize().width
    local offset = width1 - (width1 + width2)*0.5
    self.ui.m_surplusLabel:setPositionX(offset-1)
    self.ui.m_surplusNumLabel:setPositionX(offset+1)

    local curData = self.m_data.confArr[curLevel]
    self.m_curData = curData
    if curData then
        self.ui.m_investNumLabel:setString(curData.gold_num)
        self.ui.m_investGoldSign:setVisible(true)
        self.ui.m_investNumLabel:setVisible(true)
        self.ui.m_investButton:setEnabled(self.m_data.remain > 0)
    else
        self.ui.m_investGoldSign:setVisible(false)
        self.ui.m_investNumLabel:setVisible(false)
        self.ui.m_investLabel:setString(getLang("9401191"))
        self.ui.m_investButton:setEnabled(false)
        self.ui.m_investLabel:setPositionY(self.ui.m_investButton:getPositionY())
    end
    self:update()
    return true
end

function GoldVowView:oninvestButtonClick()
    -- dump("111111111111111111111111111111111")
    if GlobalDataCtr.getPlayerGold() < tonumber(self.m_curData.gold_num) then
        -- LuaController:flyHint("", "", getLang("111909"))
        YesNoDialog:call("gotoPayTips")
        return
    end
    GoldVowController:getWishData()
    self.ui.m_investButton:setEnabled(false)
end

function GoldVowView:onClickRecord()
    local saveKey = "GoldVowRecord_" .. GlobalDataCtr.getUuid()
    local str = cc.UserDefault:getInstance():getStringForKey(saveKey, "")
    -- str = ""
    if str == "" then
        LuaController:flyHint("", "", getLang("9401351"))
        -- LuaController:flyHint("", "", ("@乌尼，暂无许愿记录"))
        return
    end

    local tbl = string.split(str, ";")
    local showText = ""
    for _, addGold in pairs(tbl) do
        if addGold ~= "" then
            if showText == "" then
                showText = getLang("9401350", addGold)
            else
                showText = showText.."\n"..getLang("9401350", addGold)
                
            end
        end
    end

    YesNoDialog:show(showText) 
end





return GoldVowView
 