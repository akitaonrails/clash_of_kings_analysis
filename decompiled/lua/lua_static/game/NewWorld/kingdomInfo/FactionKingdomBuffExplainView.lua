-- 附属国列表
local FactionCtrIns = require("game.NewWorld.FactionController").getInstance()
local FactionKingdomBuffExplainView = class("FactionKingdomBuffExplainView",
    function()
        return PopupBaseView:create()
    end
)
FactionKingdomBuffExplainView.__index = FactionKingdomBuffExplainView

function FactionKingdomBuffExplainView:create(param)
    local view = FactionKingdomBuffExplainView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FactionKingdomBuffExplainView.ccbi", 0, nil,true,
    { "onClickCloseBtn"})
    if view:initView(param) then
        return view
    end
end


-- 6727	纷争古迹攻击力-纷争阶段时处于古迹中的全兵种攻击力百分比
-- 6728	纷争古迹防御力-纷争阶段时处于古迹中的全兵种防御力百分比
-- 6729	纷争古迹生命力-纷争阶段时处于古迹中的全兵种生命力百分比
function FactionKingdomBuffExplainView:initView(param)
    registerTouchHandler(self)
    
    self.ui.m_titleName:setString(getLang("52248265"))
    local id = param.kingdomInfo.serverId
    if FactionCtrIns.m_serverBuffArr[id] and   FactionCtrIns.m_serverBuffArr[id].CLASH_KINGDOM_BUFF  then 

        local  CLASH_KINGDOM_BUFF =  FactionCtrIns.m_serverBuffArr[id].CLASH_KINGDOM_BUFF

        local atk = FactionCtrIns:FormatNum(tonumber(CLASH_KINGDOM_BUFF["6727"] or 0) ) 
        local def = FactionCtrIns:FormatNum(tonumber(CLASH_KINGDOM_BUFF["6728"] or 0) )
        local hp  = FactionCtrIns:FormatNum(tonumber(CLASH_KINGDOM_BUFF["6729"] or 0))

        self.ui.m_pLabelExp:setString(getLang("52248268",atk.."%",def.."%",hp.."%"))

        
    end 

  
   
   
    return true
end

function FactionKingdomBuffExplainView:onEnter()
end

function FactionKingdomBuffExplainView:onExit()
end

function FactionKingdomBuffExplainView:onCleanup()
end

function FactionKingdomBuffExplainView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bgNode, x, y) then
        self.touchType = 1
    end
    return true
end

function FactionKingdomBuffExplainView:onTouchMoved(x, y)

end

function FactionKingdomBuffExplainView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bgNode, x, y)==false then
        PopupViewController:call("removeLastPopupView")
    end
end

function FactionKingdomBuffExplainView:onClickCloseBtn()
    PopupViewController:call("removeLastPopupView")
end

function FactionKingdomBuffExplainView:refreshView(data)
    self.ui:setTableViewDataSource("m_infoList", data.kingdomInfo.belongKingdom)
end

return FactionKingdomBuffExplainView