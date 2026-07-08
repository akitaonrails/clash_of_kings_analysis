-- @Author:fenghaibin 
-- @Date: 2021-04-09
-- @Description: 积分商城 签到
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local ScoreMallSignIn = class("ScoreMallSignIn", cc.Layer)
function ScoreMallSignIn:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"ScoreMallSignIn.ccbi",0,viewSize,true,nil)
    self:initView(params.data)
end

function ScoreMallSignIn:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.ScoreMall.ScoreMallMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ScoreMallSignIn:initView(data)
    self:getMgrIns():getEvent('refreshSignInView'):add(self.updateView,self)
    self:initTableView()
    self:updateView(data)
end

function ScoreMallSignIn:onCleanup()
    self:getMgrIns():getEvent('refreshSignInView'):remove(self.updateView,self)
end

function ScoreMallSignIn:updateView(data)
    self.m_data = data
    local taskArr = data.taskArr
    if table.isNilOrEmpty(taskArr) then
        self.ui.m_desInfo:setString(getLang('180144'))
        self.ui.m_contentTable:setVisible(false)
    else
        self:setTableViewDataSource("m_contentTable", taskArr)
    end
end

function ScoreMallSignIn:onSwitchChanged(isSelect)
    if not isSelect then
        return
    end
end

function ScoreMallSignIn:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.ScoreMall.ScoreMallSignInCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "ScoreMallSignInCell")
end

function ScoreMallSignIn:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

return ScoreMallSignIn