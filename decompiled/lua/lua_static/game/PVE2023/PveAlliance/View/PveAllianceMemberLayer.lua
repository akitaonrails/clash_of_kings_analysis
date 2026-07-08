
---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 联盟成员视图类
---------------------------------------------------------------------------------------------
local PveAllianceMemberLayer = class("PveAllianceMemberLayer", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveAllianceMemberLayer:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"PveAllianceMemberLayer.ccbi",0,viewSize,true,{
    })
	self:initView()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveAllianceMemberLayer:initView()
    self.m_pveAllianceMgr = PveAllianceMgr.getInstance()
    self.m_commond = self.m_pveAllianceMgr:getAllianceCommod()
    self.m_query = self.m_pveAllianceMgr:getAllianceQuery()
    gNotifierCenter:listen(PveAllianceEvents.ON_ALLIANCE_DATA_BACK, self.refreshView, self)
    self:initTableView()
    self:initStaticTxt()
    self.m_commond:reqPveAllianceData()
end
---------------------------------------------------------------------------------------------
-- initStaticTxt -- 初始化静态label
---------------------------------------------------------------------------------------------
function PveAllianceMemberLayer:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_tittle1, getLang('9440900')},
        {self.ui.m_tittle2, getLang('52525371')},
        {self.ui.m_tittle3, getLang('115235')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveAllianceMemberLayer:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图
---------------------------------------------------------------------------------------------
function PveAllianceMemberLayer:onExit()
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveAllianceMemberLayer:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveAllianceMemberLayer:refreshView()
    local data = self.m_query:getAllianceData()

    table.sort(data, function(a, b)
        if a.online ~= b.online then
            return atoi(a.online) > atoi(b.online)
        elseif a.online == '1' then
            return atoi(a.power) > atoi(b.power)
        else
            return atoi(a.lastOnlineTime) > atoi(b.lastOnlineTime)
        end
    end)

    self:setTableViewDataSource('m_listView', data)
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化tableview
---------------------------------------------------------------------------------------------
function PveAllianceMemberLayer:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.PVE2023.PveAlliance.View.PveAllianceMemberCell", 1, 5, "PveAllianceMemberCell")
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview，记录位移offset
---------------------------------------------------------------------------------------------
function PveAllianceMemberLayer:setTableViewDataSource(tvName, data)
    local offset = self.ui.m_listView:getContentOffset()
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.ui.m_listView:setContentOffset(offset)
    end
end
return PveAllianceMemberLayer