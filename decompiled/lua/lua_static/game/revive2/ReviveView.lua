--[[ 
    流亡者之塔--流亡者大厅
 ]]
local ReviveView = class("ReviveView", function() return  PopupBaseView:comFunc("create",0) end)
ReviveView.__index = ReviveView

local ReviveController = require("game.revive2.ReviveController").getInstance()

local PROP_NORMAL = 200066  --普通蜡烛

local CurrentType = { player=0, kingdom=1}

function ReviveView:create()
    local view = ReviveView.new()
	Drequire("game.revive2.ReviveView_ui"):create(view, 1)

	if view:initView() == false then
		return nil
	end
    return view
end

function ReviveView:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
    self.curViewType = CurrentType.player

    -- 是否开启获取更多蜡烛开关
    self.candle_package = CCCommonUtilsForLua:isFunOpenByKey("candle_package") 
    self.ui.m_nodeProp:setVisible(self.candle_package)

    -- 粒子动画
    local _rootPath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/skinparticle"
    for i=1,6 do
        local tmpName = "m_parnode" .. tostring(i)
        if self.ui[tmpName] then
            local particle = ParticleController:call("createParticleForLua", _rootPath .. "/UICandle_2")
            if particle then
                self.ui[tmpName]:addChild(particle)
            end
        end
    end
    if self.ui.m_parnode3 then
        local particle = ParticleController:call("createParticleForLua", _rootPath .. "/UICandle_1")
        if particle then
            self.ui.m_parnode3:addChild(particle)
        end
    end
    if self.ui.m_parnode6 then
        local particle = ParticleController:call("createParticleForLua", _rootPath .. "/UICandle_1")
        if particle then
            self.ui.m_parnode6:addChild(particle)
        end
    end
    if self.ui.m_parnode7 then
        for i=0,2 do
            local particle = ParticleController:call("createParticleForLua", _rootPath .. "/CrossServerRelive_" .. i)
            if particle then
                self.ui.m_parnode7:addChild(particle)
                particle:setPosition(0,0)
            end
        end
    end

    -- 设置底部
    local viewSize = self.ui.m_nodeList:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeBottom:removeFromParent()
    scrollView:addChild(self.ui.m_nodeBottom)
    local contentSize = self.ui.m_nodeBottom:getContentSize()
    scrollView:setContentSize(contentSize)
    scrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height))
    self.ui.m_nodeList:addChild(scrollView)

    -- 能否赐福
    local _playerInfo = GlobalData:comFunc("getPlayerInfo",0)
    if _playerInfo then
        local _officer = atoi(_playerInfo:getProperty("officer"))
        self.v_canBless = (_officer >= 216000 and _officer <= 216008)
        self.ui.m_nodeBless:setVisible(self.v_canBless)
        self.ui.m_btnBless:setEnabled(self.v_canBless)
    else
        self.ui.m_nodeBless:setVisible(false)
        self.blessTime = 0
    end

    self:refreshSkills()
    return true
end

function ReviveView:onEnter()
    registerScriptObserver(self, self.refreshView, "ReviveView:refreshView")
	registerScriptObserver(self, self.refreshView, PAYMENT_COMMAND_RETURN)
	registerScriptObserver(self, self.refreshSkills, "msg_dragonactiveskill_data_back")
	registerScriptObserver(self, self.refreshSkills, "dragonTalentInfo")
	registerScriptObserver(self, self.refreshAll, "msg_dragonactiveskill_use_back")
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:scheduleBack() end, 1, false)
    self:scheduleBack()
    self:refreshView()
end

function ReviveView:onExit()
    unregisterScriptObserver(self, "ReviveView:refreshView")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "msg_dragonactiveskill_data_back")
    unregisterScriptObserver(self, "dragonTalentInfo")
    unregisterScriptObserver(self, "msg_dragonactiveskill_use_back")
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end

-- ---------------------------------------------------
function ReviveView:changeView(vtype) 
    local _isPlayer = (vtype == CurrentType.player)
    self.ui.m_labelTitle2:setString(_isPlayer and getLang("550029") or getLang("145042"))    --550029=个人空间   145042=王国捐献
    self.ui.m_nodeLeft:setVisible(not _isPlayer)
    self.ui.m_sprLeft:stopAllActions()
    if not _isPlayer then
        local scale1 = cc.ScaleTo:create(0.5, 1.3)
        local scale2 = cc.ScaleTo:create(0.5, 1)
        local sequence = cc.Sequence:create(scale1, scale2)
        local action = cc.RepeatForever:create(sequence)
        self.ui.m_sprLeft:runAction(action)
    end
    self.ui.m_sprRight:stopAllActions()
    self.ui.m_nodeRight:setVisible(false)
    self.ui.m_nodeRedDoor:setVisible(not _isPlayer)
    self.ui.m_proPersonal:setVisible(_isPlayer)
    self.ui.m_nodeTip:setVisible(_isPlayer)
    self.ui.m_proKingdom:setVisible(not _isPlayer)
    self.ui.m_pLabelTTF18Free:setString("")
    self.v_freeRevive = false
end

function ReviveView:scheduleBack()
    local _stamp = getTimeStamp()    
    -- 召回结束倒计时
    local _reviveTime = ReviveController:getActivity("et", 0)
    if _reviveTime > _stamp then
        -- 145046=召回仪式将于{0}后结束
        self.ui.m_labelTime:setString(getLang("145046", format_time(_reviveTime - _stamp)))
    end

    -- 更新赐福倒计时
    if self.v_canBless then
        self.blessTime = ReviveController:getCD("nextBlessTime")
        if self.blessTime > 0 then
            local passTime = self.blessTime - _stamp
            if passTime > 0 then
                self.ui.m_btnBless:setEnabled(false)
                self.ui.m_labelBless:setString(string.format("%s\n%s", getLang("145045"), format_time(passTime)))  --145045=下次赐福
            else
                self.ui.m_btnBless:setEnabled(true)
            end
        end
    end
end

function ReviveView:refreshView()
    self:changeView(self.curViewType)
    if self.curViewType == CurrentType.player then
        self:refreshPersional()
    else
        self:refreshKingdom()
    end
end

function ReviveView:refreshSkills(ref)
    if ref then
        local dragonId = ref:getCString()
        for _,v in ipairs(self.dragonIds or {}) do
            if v ~= dragonId then
                return
            end
        end
    end

    self.ui.m_nodeDes:setVisible(false)
    local data = {}
    self.dragonIds = {}
    local dragonSkillIds = DragonActiveSkillManager.getInstance():getOwnDragonActiveSkillIds()
    for _,v in pairs(dragonSkillIds or {}) do
        local type = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill",v,"type")
        if type == "25" then
            table.insert(data, { id = v, parent = self })
            table.insert(self.dragonIds, CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill",v,"born_dragon"))
        end
    end
    
    if table.isNilOrEmpty(data) == false then
        table.sort(data, function(a, b)
            return atoi(a.id) < atoi(b.id)
        end)
        self.ui:setTableViewDataSource("m_tableViewSkills", data)
    end
end

function ReviveView:refreshAll()
    self:refreshView()
    self:refreshSkills()
end

function ReviveView:refreshPersional() --个人
    local _propMax = ReviveController.v_reviveAllCost - ReviveController:getPersonalData("useitemsum", 0)
    local _proMax = ReviveController:getPersonalData("deadsum", 0) - ReviveController:getPersonalData("userPubDeadNum", 0)
    local _proCur = 0
    for _,v in pairs(ReviveController:getPersonalData("userCemeteryRecalled") or {}) do
        _proCur = _proCur + atoi(v)
    end
    local _doorCur = ReviveController:getPersonalData("contributionvalue", 0)
    local _doorMax = ReviveController:getPersonalData("needcontributionvalue", 0)
    local _cost = math.max(_doorMax, 0)

    -- 下一次可恢复的数量
    local _reviveNum = ReviveController:getPersonalData("revivesumthistime", 0)
    -- 免费捐献
    local _freenum = ReviveController:getPersonalData("freenum", 0)
    if _freenum > 0 then
        self.v_freeRevive = true
        self.ui.m_btnReviveAll:setVisible(false)
        self.ui.m_labelReviveAll:setVisible(false)
        self.ui.m_labelTip:setString(getLang("145050").. _freenum)   --145050=可免费召回的流亡者：
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRevive, getLang("550038"))  --550038=免费捐献
        self.ui.m_pLabelTTF18Free:setString(getLang("550034"))  --550034=*初次捐献不消耗蜡烛
    elseif _reviveNum <= 0 then
        self.ui.m_nodeRight:setVisible(true)
        local scale1 = cc.ScaleTo:create(0.5, 1.3)
        local scale2 = cc.ScaleTo:create(0.5, 1)
        local sequence = cc.Sequence:create(scale1, scale2)
        local action = cc.RepeatForever:create(sequence)
        self.ui.m_sprRight:runAction(action)

        self.ui.m_pLabelTTF18Free:setString(getLang("550027"))  --550027=个人空间流亡者已全部召回  \n快前往王国空间！
        self.ui.m_btnReviveAll:setVisible(false)
        self.ui.m_labelReviveAll:setVisible(false)
        self.ui.m_btnRevive:setVisible(false)
    else
        if _doorCur >= _doorMax then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRevive, getLang("145051"))  --145051=召回
        else
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRevive, getLang("145013"))  --145013=捐献
        end
    end

    if self.v_freeRevive == false then
        if _reviveNum > 0 then
            --检查蜡烛是否够用
            if CCCommonUtilsForLua:isFunOpenByKey("summon_all") then
                self.ui.m_btnReviveAll:setVisible(true)
                self.ui.m_labelReviveAll:setVisible(true)
                self.ui.m_labelReviveAll:setString(getLang("138292",_propMax))   -- 138292=全部召回（{0}）
            else
                self.ui.m_btnReviveAll:setVisible(false)
                self.ui.m_labelReviveAll:setVisible(false)
            end
        end
        self.ui.m_labelTip:setString(getLang("550040", CC_ITOA_K(_reviveNum))) --550040=可召回士兵：{0}
    end

    self:refreshCommon(_proCur, _proMax, _doorCur, _doorMax, _cost)
end

function ReviveView:refreshKingdom() --王国
    local _proCur = ReviveController:getKingdomData("totalcontribution", 0)
    local _proMax = ReviveController:getKingdomData("needcontributionsum", 0)
    
    self:refreshCommon(_proCur, _proMax, _proCur, _proMax, 1)
    self.ui.m_btnReviveAll:setVisible(false)
    self.ui.m_labelReviveAll:setVisible(false)
    self.ui.m_btnRevive:setVisible(true)
    self.ui.m_btnRevive:setEnabled(_proCur < _proMax)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRevive, getLang("145013"))  --145013=捐献
end

-- 更新公共部分
function ReviveView:refreshCommon(_proCur, _proMax, _doorCur, _doorMax, _cost)
    -- 蜡烛数量
    self.ui.m_labelPropNormal:setString(string.format("x%d", ReviveController:getPropCount(0)))
    self.ui.m_labelPropTime:setString(string.format("x%d", ReviveController:getPropCount(1)))
    self.ui.m_labelProp:setString(string.format("%d/%d", ReviveController:getPropCount(), _cost))

    self.ui.m_labelProcess:setString(string.format("%s/%s", CC_ITOA_K(_proCur), CC_ITOA_K(_proMax)))
    if _proCur >= _proMax or _proMax <= 0 then
        self.ui.m_labelTip:setString(getLang("550024")) --550024=没有可召回的士兵
        if _proMax <= 0 then
            if self.curViewType == CurrentType.player then
                self.ui.m_proPersonal:setScaleX(0)
            else
                self.ui.m_proKingdom:setScaleX(0)
            end
        elseif _proCur >= _proMax then
            if self.curViewType == CurrentType.player then
                self.ui.m_proPersonal:setScaleX(1)
            else
                self.ui.m_proKingdom:setScaleX(1)
            end             
        end
    else
        -- 进度
        local _process = _proCur / _proMax
        _process = math.min(1, math.max(0, _process))
        if self.curViewType == CurrentType.player then
            self.ui.m_btnRevive:setVisible(true)
            self.ui.m_btnRevive:setEnabled(_proCur < _proMax)
            self.ui.m_proPersonal:setScaleX(_process)
        else
            self.ui.m_btnReviveAll:setVisible(false)
            self.ui.m_labelReviveAll:setVisible(false)
            self.ui.m_proKingdom:setScaleX(_process)
        end   
    end

    -- -----------------------------
    local _height = 1
    local _doorPercent = 0
    if _doorMax > 0 then
        _doorPercent = math.min(_doorCur / _doorMax, 1)
        _doorPercent = math.max(_doorPercent,0)
    end

    if self.m_doorPro1 then
        if self.v_doorPercent ~= _doorPercent then
            _height = self.m_doorPro1:getContentSize().height * _doorPercent
            
            local _delta = 0.3
            local _scale1 = cc.ScaleTo:create(_delta, 1, _doorPercent)
            if self.m_doorPro1 then
                self.m_doorPro1:stopAllActions()
                self.m_doorPro1:runAction(cc.Sequence:create(_scale1))
            end

            local _move1 = cc.MoveTo:create(_delta, cc.p(0, _height))
            if self.m_doorPro2 then
                self.m_doorPro2:stopAllActions()
                self.m_doorPro2:runAction(cc.Sequence:create(_move1))
            end

            local _move2 = cc.MoveTo:create(_delta, cc.p(120, _height))
            if self.m_doorParticle1 then
                self.m_doorParticle1:stopAllActions()
                self.m_doorParticle1:runAction(cc.Sequence:create(_move2))
            end
            if self.m_doorParticle2 then
                self.m_doorParticle2:stopAllActions()
                self.m_doorParticle2:runAction(cc.Sequence:create(_move2))
            end            
            if self.m_doorParticle3 then
                self.m_doorParticle3:stopAllActions()
                self.m_doorParticle3:runAction(cc.Sequence:create(_move2))
            end
            
            self.v_doorPercent = _doorPercent
        end
    else
        self.v_doorPercent = _doorPercent
        self.m_doorPro1 = CCLoadSprite:call("createSprite", "fuhuo_rightbar.png")
        self.m_doorPro1:setAnchorPoint(cc.p(0, 0))
        self.m_doorPro1:setScaleY(_doorPercent)
        _height = self.m_doorPro1:getContentSize().height * _doorPercent

        self.ui.m_parnode8:removeAllChildren(true)  
        local _rootPath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/skinparticle"
        self.m_doorParticle1 = ParticleController:call("createParticleForLua", _rootPath .. "/CrossServerRelive_bubbledown")
        if self.m_doorParticle1 then
            self.m_doorParticle1:setAnchorPoint(cc.p(0, 1))
            self.ui.m_parnode8:addChild(self.m_doorParticle1)
            self.m_doorParticle1:setPosition(120, _height)
        end

        self.ui.m_parnode8:addChild(self.m_doorPro1)

        self.m_doorParticle2 = ParticleController:call("createParticleForLua", _rootPath .. "/CrossServerRelive_bubble")
        if self.m_doorParticle2 then
            self.ui.m_parnode8:addChild(self.m_doorParticle2)
            self.m_doorParticle2:setPosition(120, _height)
        end

        self.m_doorPro2 = CCLoadSprite:call("createSprite", "fuhuo_rightbar1.png")
        if self.m_doorPro2 then
            self.m_doorPro2:setAnchorPoint(cc.p(0, 1))
            self.ui.m_parnode8:addChild(self.m_doorPro2)
            self.m_doorPro2:setPosition(0,_height)
        end
        self.m_doorParticle3 = ParticleController:call("createParticleForLua", _rootPath .. "/CrossServerRelive_bubbleup")
        if self.m_doorParticle3 then
            self.ui.m_parnode8:addChild(self.m_doorParticle3)
            self.m_doorParticle3:setPosition(120,_height)
        end
    end
end

-- 点击左箭头
function ReviveView:onClickBtnLeft()
    self.curViewType = CurrentType.player
    self:refreshView()
end

-- 点击右箭头
function ReviveView:onClickBtnRight()
    self.curViewType = CurrentType.kingdom
    self:refreshView()
end

-- 点击赐福
function ReviveView:onClickBtnBless()
    
    if self.v_canBless and self.ui.m_btnBless:isEnabled() then
        self.ui.m_btnBless:setEnabled(false)
        ReviveController:reqReviveBless()
    end
end

-- 点击信息
function ReviveView:onClickTipBtn(  )
    local params = {}
    params.title = getLang("138082")    --138082=规则说明
    params.info = getLang("550028") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

-- 点击捐献
function ReviveView:onClickBtnRevive()
    
    self.ui.m_btnRevive:setEnabled(false)
    if self.curViewType == CurrentType.player then
        if self.v_freeRevive then 
            ReviveController:reqReviveFree()
        else
            local _doorCur = ReviveController:getPersonalData("contributionvalue", 0)
            local _doorMax = ReviveController:getPersonalData("needcontributionvalue", 0)
            if _doorCur >= _doorMax then    --召回
                ReviveController:reqReviveBack()
            else    --捐献
                ReviveController:reqRevive(_doorMax - _doorCur)
            end
        end
    else
        ReviveController:reqRevive(1)
    end
end

-- 点击全部捐献
function ReviveView:onClickBtnReviveAll()
    
    if self.ui.m_btnReviveAll:isVisible()then
        local propCost = ReviveController.v_reviveAllCost - ReviveController:getPersonalData("useitemsum", 0)
        if ReviveController:getPropCount() < propCost then
            LuaController:flyHint("", "", getLang("164371"))    --164371=道具数量不足，无法使用
            return
        end

        local function confirm()
            self.ui.m_btnReviveAll:setEnabled(false)
            ReviveController:reqReviveAllBack()
        end
        --145066=领主大人：需要使用500根圣洁蜡烛召回您在个人空间内的所有流亡者。
        YesNoDialog:call("show", getLang("145066", propCost), cc.CallFunc:create(confirm))
    end
end

-- 点击门
function ReviveView:onClickBtnDetail()
    if self.curViewType == CurrentType.player then
        local view = Drequire('game.revive2.ReviveDetailView'):create(1)
        PopupViewController:call("addPopupView", view)
    else        
        local view = Drequire('game.revive2.ReviveDetailView'):create(2)
        PopupViewController:call("addPopupView", view)
    end
end

-- 点击FAQ
function ReviveView:onClickBtnFaq()
    LuaController:call("showFAQ","45228")
end

-- 点击购买蜡烛
function ReviveView:onClickBtnAddProp()
    if self.candle_package then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(PROP_NORMAL))
        PopupViewController:call("addPopupView", view)
    end
end

-- 点击蜡烛排行榜
function ReviveView:onClickBtnRank1()
    local view = Drequire("game.revive2.ReviveRankView"):create(0)
    PopupViewController:call("addPopupInView", view)
end

-- 点击死兵排行榜
function ReviveView:onClickBtnRank2()
    local view = Drequire("game.revive2.ReviveRankView"):create(1)
    PopupViewController:call("addPopupInView", view)
end

function ReviveView:onTouchGrid(skill)
    self.ui.m_nodeDes:setVisible(false)

    if skill then
        local title = ""
		local desc = ""
        if DragonActiveSkillManagerNew.getInstance():isNewSkillType(skill.id) then
            title = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill",skill.id,"name"))
            desc = DragonActiveSkillManagerNew.getInstance():getDescInBook(skill.id)
        else
            local data = DragonActiveSkillManager.getInstance():getDataById(skill.id)
            if nil == data then
                return
            end
            title = data:getName()
            desc = data:getDescriptionByLevel(data:getLevel())
        end
        -- 设置标题
		self.ui.m_labelDesTitle:setString(title)
        self.ui.m_labelDes:setString(desc)
		
		local th = self.ui.m_desBg:getContentSize().height
		local wp = skill.ui.m_nodeIcon:convertToWorldSpace(cc.p(0, 0))
		local pos = self.ui.m_tableViewSkills:convertToNodeSpace(wp)
		local posy = pos.y + th * 0.5 + 60
        self.ui.m_nodeDes:setPositionY(posy)
        self.ui.m_nodeDes:setVisible(true)
    end
end

return ReviveView