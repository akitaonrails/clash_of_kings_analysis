
local KingReturnCell = class("KingReturnCell",
    function()
        return cc.Layer:create()
    end
)
KingReturnCell.__index = KingReturnCell
function KingReturnCell:create(idx)
    local ret = KingReturnCell.new()
    Drequire("game.activity.toNewServer.KingReturnCell_ui"):create(ret)
    return ret
end

function KingReturnCell:ctor ()
    self.ctl = ToNewServerController.getInstance()
    
end

local MSG_KING_RETURN_UPDATE_TIP_COUNT = "return_cell_refresh_tip_count"
function KingReturnCell:onEnter()
    self:registerEvents()
end

function KingReturnCell:onExit()
    -- CCSafeNotificationCenter:call("unregisterScriptObserver", self, MSG_KING_RETURN_UPDATE_TIP_COUNT)
    unregisterScriptObserver(self, MSG_KING_RETURN_UPDATE_TIP_COUNT)
end

function KingReturnCell:registerEvents()
    -- local function onRefreshTipCount( ref )
    --     self:refreshTipCount()
    -- end
    -- local handler = self:registerHandler(onRefreshTipCount)
    registerScriptObserver(self, self.refreshTipCount, MSG_KING_RETURN_UPDATE_TIP_COUNT)
end

function KingReturnCell:refreshTipCount( )
    if self.m_info and self.m_info.ctrl then
        local num = self.m_info.ctrl:getTipsCount()
        if num and num > 0 then
            self.ui.m_questTipBG:setVisible(true)
            self.ui.m_questTipNum:setVisible(true)
            self.ui.m_questTipNum:setString(tostring(num))
        else
            self.ui.m_questTipBG:setVisible(false)
            self.ui.m_questTipNum:setVisible(false)
        end
        self.ctl:setCellCurrentTipCount(self.m_info.index, num)
        -- CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_WELFARE_ICON_TIP_FAST)
    end
end

function KingReturnCell:refreshCell (info , idx)
    -- dump(info, "hxq KingReturnCell:refreshCell is: ", 10)
    local isResOk = DynamicResourceController2:call("checkDynamicResource", "king_return_face")
    self.m_info = info
    local spr = info.ctrl:getObjIcon()
    --默认使用动态资源
    -- dump(isResOk,"hxq isResOk is")
    if isResOk == false then
        if info.key == 'login' then
            spr = CCLoadSprite:call("createSprite","icon_king_return_login.png")
        elseif info.key == 'level'then
            spr = CCLoadSprite:call("createSprite","icon_king_return_role.png")
        elseif info.key == 'discount' then
            spr = CCLoadSprite:call("createSprite","icon_king_return_libao.png")
        elseif info.key == 'mission' then
            spr = CCLoadSprite:call("createSprite","icon_king_return_task.png")
        elseif info.key == 'friendMission' then
            spr = CCLoadSprite:call("createSprite","icon_king_return_task.png")
        end
    end
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(spr)

    -- 名称
    self.ui.m_objName:setString(info.ctrl:getObjName())
    self:setSelectState(info.beSelect)

    self:refreshTipCount()
    self:registerEvents()
end

function KingReturnCell:getDataInfo()
    return self.m_info
end

function KingReturnCell:setSelectState(selectState)
    -- dump(selectState, "KingReturnCell:setSelectState selectState is: ")
    self.m_info.beSelect = selectState
    self.ui.m_sprNode:setVisible(selectState)
    self.ui.m_sprNode:removeAllChildren()
    self.ui.m_sprNode:setRotation(45)
    local par1 = ParticleController:call("createParticle", "libaogolw")
    if par1 then 
        par1:setScale(1.05)
        self.ui.m_sprNode:addChild(par1)
    end
    
    if selectState then
        self.ui.m_objName:setColor(cc.c3b(244, 221, 105))
    else
        self.ui.m_objName:setColor(cc.c3b(247, 231, 200))
    end
end


return KingReturnCell

