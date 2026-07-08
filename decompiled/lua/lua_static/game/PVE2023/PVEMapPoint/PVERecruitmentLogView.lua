--pve探索出奖励
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
local PVERecruitmentLogView = class("PVERecruitmentLogView",
    function ( )
        return PopupBaseView:create()
    end)
function PVERecruitmentLogView:create(params)
    local view = PVERecruitmentLogView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PVERecruitmentLogView.ccbi",0,nil,true,{"onClickBtnOK"})
    if view:initView(params) then
        return view
    end
end

function PVERecruitmentLogView:initView(params)
    PVEMapCtl:reqPointDetail( params.index)
    self.ui.m_lbTitle:setString(getLang("52630544"))
   
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn,getLang("151774"))
    return true
end
function PVERecruitmentLogView:refreshNode(tbl)
  
    self.ui.m_lbTip:setString(getLang("52630546"))
    local logs =  tbl.buildInfo.remainInfo.logs
    --排序根据时间倒序

    table.sort(logs,function(a,b)
        local loga = string.split(a.log,";")
        local logb = string.split(b.log,";")
        local timea = tonumber(loga[3])
        local timeb = tonumber(logb[3])
        return timea > timeb
    end)
    self.ui.m_lbTip:setVisible( table.isNilOrEmpty(logs))
    TableViewSmoker:createView(self.ui, "m_listTableView", "game.PVE2023.PVEMapPoint.PVERecruitmentLogCell", 1, 10, "PVERecruitmentLogCell")
    TableViewSmoker:refreshTableView(self.ui, "m_listTableView", logs)
end
-- 领奖
function PVERecruitmentLogView:onClickBtnOK()
   
    PopupViewController:call("removePopupView", self)
end
function PVERecruitmentLogView:onEnter()
   
    gNotifierCenter:listen("MSG_PVE_WORLD_GET_DETAIL", self.refreshNode, self)
end

function PVERecruitmentLogView:onExit()
   
    gNotifierCenter:ignore("MSG_PVE_WORLD_GET_DETAIL", self.refreshNode, self)
end

return PVERecruitmentLogView