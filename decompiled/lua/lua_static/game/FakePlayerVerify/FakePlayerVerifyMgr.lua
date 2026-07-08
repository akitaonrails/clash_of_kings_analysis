-- @Author:fenghaibin 
-- @Date: 2022-02-18
-- @Description: 玩家验证 信息管理类

local FakePlayerVerifyMgr = class("FakePlayerVerifyMgr")
local _FakePlayerVerifyMgr = _FakePlayerVerifyMgr or nil

function FakePlayerVerifyMgr.getInstance()
    if not _FakePlayerVerifyMgr then 
        _FakePlayerVerifyMgr = FakePlayerVerifyMgr.new() 
    end
    return _FakePlayerVerifyMgr
end

function FakePlayerVerifyMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function FakePlayerVerifyMgr:reqRefreshData( )
    utils.requestServer("fakePlayerVerify.refresh",nil,nil,function ( tbl )
        self.m_curData = tbl
        self:getEvent('refreshViewEvent'):emit(tbl)
    end)
end

function FakePlayerVerifyMgr:reqAnswerReward( opt_idx )
    utils.requestServer("fakePlayerVerify.answer",
    {{"answer", CCInteger:create(opt_idx)}},nil,function ( tbl )
        if tbl.success == '1' then
            LuaController:flyHint("", "", getLang("650430"))
            createTableFlyReward(tbl.reward)
        end
        -- self:getEvent('onAnswerBack'):emit(self.m_curData)
    end)
end

function FakePlayerVerifyMgr:showView(data)
    if not self:checkOpen() then
        return
    end
    local view = Drequire("game.FakePlayerVerify.FakePlayerVerifyView"):create(data)
end

function FakePlayerVerifyMgr:checkOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('fake_player_verify')
    -- return true
end

function FakePlayerVerifyMgr:isCanShowEnterIcon()
    -- return self:checkOpen()
    return false
end

function FakePlayerVerifyMgr:handlePushedMsg( tbl )
    if self:checkOpen() then
        self.m_curData = tbl
        self:showView(tbl)
    end
end

function FakePlayerVerifyMgr:getIconConfig()
    return {iconName = "game.FakePlayerVerify.FakePlayerVerifyViewIcon", iconType = 6, order = 0.1}
end

function FakePlayerVerifyMgr:tryCreateIcon()
    if not self:isCanShowEnterIcon() then
        return
    end
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function FakePlayerVerifyMgr:tryShowIcon( isShow )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "visibility",
    visible=isShow}) 
end

function FakePlayerVerifyMgr:tryDestroyIcon(  )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "destroy"}) 
end

function FakePlayerVerifyMgr:isResReady()
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("FakePlayerVerify_face"))
end

return FakePlayerVerifyMgr