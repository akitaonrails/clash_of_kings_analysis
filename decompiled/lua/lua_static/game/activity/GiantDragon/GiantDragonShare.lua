-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 协作任务分享

local GiantDragonShare = class("GiantDragonShare", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local FRIEND_FRIEND = 1 -- 好友关系 1
function GiantDragonShare:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"GiantDragonShare.ccbi",0,nil,true)
    self:initView(params)
end

function GiantDragonShare:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()
    end
    return self.m_mgrIns
end

function GiantDragonShare:initView(params)
    self.m_data = params
    self:registerTouchFuncs()
    FriendsController:call("getInstance"):call("startGetFriendsData")

    self:initTableView()
    self:getMgrIns():getEvent('onShareDataBack'):add(self.refreshView,self)
    registerScriptObserver(self, self.initShareData, "FriendsLastMailInfoUpdeta")

    self.ui.m_titleTxt:setString(getLang("52247013"))
    self.m_switchNames = { getLang('52247014'), getLang('52247015')}
    self:setSwitch()

    local lineUUId = params.lineData.lineUUId
    self:getMgrIns():reqShareLine(lineUUId, params.nodeIndex)
	return true
end

function GiantDragonShare:onCleanup()
    self:getMgrIns():getEvent('onShareDataBack'):remove(self.refreshView,self)
    unregisterScriptObserver(self, "FriendsLastMailInfoUpdeta")
end

function GiantDragonShare:initShareData()
    local titleTbl = self:getMgrIns():getShareTxtTbl()
    local groupTxtTbl = self:getMgrIns():getGroupTxtTbl()
    local lineData = self.m_data.lineData
    local curGourpIdx = atoi(lineData.groupIndex)
    local tmpData = {}
    -- 王国联盟频道
    local firstTbl = {}
    local mineUid = PlayerInfoController:getUid()
    local myAllianceId = PlayerInfoController:getAllianceId()
    local myServerId = PlayerInfoController:getSelfServerId()
    if PlayerInfoController:isInAlliance() then
        tmpData = { 
            channelType = 1, 
            channelId = myAllianceId,
            titleTxtId = titleTbl[curGourpIdx],
            taskTxtId = groupTxtTbl[curGourpIdx][2], 
        }
        table.insert(firstTbl, tmpData)
    end
    tmpData = { 
        channelType = 0, 
        channelId = myServerId, 
        titleTxtId = titleTbl[curGourpIdx],
        taskTxtId = groupTxtTbl[curGourpIdx][2],
    }
    table.insert( firstTbl, tmpData )
    self.m_firstTbl = firstTbl

    -- 好友数据
    local friendsTbl = {}
    local dict = FriendsController:call("getInstance"):getProperty("m_data")
    local allKeys = dict:allKeys()
	local data = arrayToLuaTable(allKeys)
    for k,v in ipairs(data) do
        local info = dict:objectForKey(v)
        local relation = info:getProperty("relation")
        local friendServerId = info:getProperty("serverId")
        if relation == FRIEND_FRIEND and myServerId == friendServerId then
            local friendUid = info:getProperty("uid")
            tmpData = { 
                channelType = 2, 
                channelId = friendUid, 
                friendInfo = info,
                titleTxtId = titleTbl[curGourpIdx],
                taskTxtId = groupTxtTbl[curGourpIdx][2],
            }
            table.insert( friendsTbl, tmpData )
        end
    end
    self.m_friendsTbl = friendsTbl

    self:refreshView()
end

function GiantDragonShare:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.m_touchNode:getContentSize().width - 20
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,50,bw},parKey="GiantDragonShare"},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
        self.m_touchGroup = touchGroup
        touchGroup:highLight(1)
	end
end

function GiantDragonShare:toggleIdx( switchIdx )
	self.curSwitchIdx = switchIdx
	self:refreshView()
end

function GiantDragonShare:refreshView()
    local tableData = self.curSwitchIdx == 1 and self.m_firstTbl or self.m_friendsTbl
    self:setTableViewDataSource("m_contentTable", tableData)
end

function GiantDragonShare:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function GiantDragonShare:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function GiantDragonShare:onTouchMoved(x, y)
end

function GiantDragonShare:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        self:closeSelf()
    end
end

function GiantDragonShare:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.GiantDragon.GiantDragonShareCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        6, "GiantDragonShareCell")
end

function GiantDragonShare:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

return GiantDragonShare