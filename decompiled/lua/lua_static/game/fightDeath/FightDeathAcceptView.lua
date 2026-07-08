--[[ 
    领主死斗：接收、拒绝界面
    2019.12.16   Awen
 ]]
local FightDeathAcceptView = class("FightDeathAcceptView", function() return PopupBaseView:create() end)
local FightDeathController = require("game.fightDeath.FightDeathController").getInstance()

function FightDeathAcceptView.create()
    CCLoadSprite:call("loadDynamicResourceByName", "FightDeath_face")
    local view = FightDeathAcceptView.new()
    Drequire("game.fightDeath.FightDeathAcceptView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function FightDeathAcceptView:initView()
    registerTouchHandler(self)

    self:refreshView()
    return true
end

function FightDeathAcceptView:refreshView()
    if FightDeathController:isHasFightInfo() then
        local CurFight = FightDeathController.CurFight
        --dump(CurFight, 'FightDeathAcceptView:refreshView   ' .. PlayerInfoController:getUid(), 10)

        self.v_isAttacker = (CurFight.Players[2].uid ~= nil and CurFight.Players[2].uid ~= PlayerInfoController:getUid())
        Dprint("FightDeathAcceptView:initView", tostring(self.v_isAttacker))

        local _player
        if self.v_isAttacker then   --发起方
            _player = CurFight.Players[2]
            self.ui.m_labelTitle:setString(getLang("9900239", _player.userName))    --9900239=您向领主{0}发起了死斗邀请！
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1, getLang("9900240"))  --9900240=放弃邀请
            self.ui.m_btn1:setPositionX(0)
            self.ui.m_btn2:setVisible(false)
        else
            _player = CurFight.Players[1]
            self.ui.m_labelTitle:setString(getLang("9900208", _player.userName))    --9900208=领主{0}向您发起了对决邀请！
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1, getLang("9900214"))  --9900214=拒绝对决
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2, getLang("9900215"))  --9900215=接受对决
        end

        if _player then
            self.ui.m_nodePic:removeAllChildren()
            local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", _player.uid, _player.pic, _player.picfraId, _player.picVer, 95)
            self.ui.m_nodePic:addChild(headIcon)

            self.ui.m_labelLevel:setString(getLang("9900209", _player.level))               --9900209=领主等级：{0}
            self.ui.m_labelPower:setString(getLang("9900210", CC_CMDITOA(atoi(_player.power))))   --9900210=领主战力：{0}
            if string.isNilOrEmpty(_player.allianceName) then
                self.ui.m_labelAlliance:setString(getLang("115207"))                        --115207=无联盟
            else
                self.ui.m_labelAlliance:setString(getLang("9900211", _player.allianceName)) --9900211=领主联盟：{0}
            end
        end
        self.ui.m_labelScope:setString(getLang("9900212", CC_ITOA_K(atoi(CurFight.ArmyScope))))--9900212=战斗规模：{0}
        self.ui.m_labelSoldierLv:setString(getLang("9900213", CurFight.ArmyLevel))          --9900213=士兵等级下限：{0}

        self:refreshTime()
    end
end

function FightDeathAcceptView:refreshTime()
    if FightDeathController.CurFight then
        local _time = FightDeathController.CurFight.Time - getTimeStamp()
        if _time > 0 then
            self.ui.m_labelTime:setString(getLang("9900216", format_time(_time)))   --9900216={0}后将自动拒绝死斗邀请
        else
            self:onClickBtnClose()
        end
    end
end

function FightDeathAcceptView:onEnter()
    if FightDeathController.CurFight then
        if self.schedule then
            self:getScheduler():unscheduleScriptEntry(self.schedule)
        end
        self.schedule = self:getScheduler():scheduleScriptFunc(function(dt) self:refreshTime() end, 1, false)
    end
    registerScriptObserver(self, self.refreshView, "FightDeathAcceptView:refreshView")
    registerScriptObserver(self, self.onClickBtnClose, "FightDeathAcceptView:onClickBtnClose")
end

function FightDeathAcceptView:onExit()
    if self.schedule then
        self:getScheduler():unscheduleScriptEntry(self.schedule)
    end
    unregisterScriptObserver(self, "FightDeathAcceptView:refreshView")
    unregisterScriptObserver(self, "FightDeathAcceptView:onClickBtnClose")
end

function FightDeathAcceptView:onClickBtnClose()
    self:closeSelf()
end

function FightDeathAcceptView:onClickBtn1()
    self:closeSelf()
    if self.v_isAttacker then
        FightDeathController:reqFightCancel()
    else
        FightDeathController:reqFightReject()
    end
end

function FightDeathAcceptView:onClickBtn2()
    self:closeSelf()
    if not self.v_isAttacker then
        FightDeathController:reqFightAccept()
    end
end
-------------------------------------------------------------- 
function FightDeathAcceptView:onTouchBegan(x, y)
    return true
end

function FightDeathAcceptView:onTouchMoved(x, y)
end

function FightDeathAcceptView:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_nodeBg, x, y) then
        self:onClickBtnClose()
    end
end

return FightDeathAcceptView