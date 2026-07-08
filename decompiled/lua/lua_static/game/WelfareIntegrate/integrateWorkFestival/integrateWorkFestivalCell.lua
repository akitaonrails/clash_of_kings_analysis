local integrateWorkFestivalCell = class('integrateWorkFestivalCell', cc.TableViewCell)

function integrateWorkFestivalCell:ctor()
    local viewSize = nil
    utils.getExtendClass( 'Template_ui' ):create(self,'WorkFestivalCell.ccbi',0,viewSize,true,{'onClickGetBtn'})
    self:initView()
end

function integrateWorkFestivalCell:initView()
    -- self.ui.m_scoreDesc:setString(getLang("160672"))
end

function integrateWorkFestivalCell:getMgrIns(  )
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.WelfareIntegrate.integrateWorkFestival.integrateWorkFestivalMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function integrateWorkFestivalCell:refreshCell( info,idx )
    self.m_info = info
    local task_info = self:getMgrIns():getLocalData(info.taskId)
    self.m_task_info = task_info
    self.ui.m_desLabel2:setString(getLang(task_info.task_name,info.goal))
    self.ui.m_numLabel:setString(string.format("%s/%s",info.cur,info.goal))
    local cur = tonumber(info.cur)
    local goal = tonumber(info.goal)
    self.ui.m_getBtn:setEnabled(cur < goal and not self:getMgrIns():isMaxPro())
    self.ui.m_gotoTxt:setString(getLang(cur < goal and "114342" or "160656"))
    self.ui.m_toolCount:setString(task_info.task_score)
end

function integrateWorkFestivalCell:setBtn(  )
end

function integrateWorkFestivalCell:onClickGetBtn( pSender )
    local tp = self.m_task_info.task_go_type
    local tid = self.m_task_info.task_go
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(tp,tid)
end

return integrateWorkFestivalCell