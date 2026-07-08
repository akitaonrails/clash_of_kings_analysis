-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 普通任务宝箱展示

local GiantDragonTaskReward = class("GiantDragonTaskReward", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function GiantDragonTaskReward:ctor(param)
    utils.getExtendClass( "Template_ui" ):create(self,"GiantDragonTaskReward.ccbi",0,nil,true,
    {'onClickGet'})
    self:initView(param)
end

function GiantDragonTaskReward:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()
    end
    return self.m_mgrIns
end

function GiantDragonTaskReward:initView()
    self:registerTouchFuncs()
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self:refreshView()
end

function GiantDragonTaskReward:refreshView()
    local getStatus = self:getMgrIns():getCurDataMem('allGroupAwardStatus')
    local canGet,finishGroup = self:getMgrIns():checkBoxCanGetReward()

    self.ui.m_labelTitle:setString(getLang('52246999'))
    self.ui.m_taskDialog:setString(getLang('52247000'))
    self.ui.m_process:setString(table.concat({finishGroup, '/4'}))
    local oriSize = self.ui.m_rwdNode:getContentSize()
    local rwdId = self:getMgrIns():getCurDataMem('allgroupReward')
    self:createIcons(rwdId, self.ui.m_rwdNode, oriSize)
    self.ui.m_btnGet:setEnabled(canGet and getStatus == '0')
    local btnTxt = getStatus == '0' and getLang('140555') or getLang('140556')
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, btnTxt)
end

function GiantDragonTaskReward:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function GiantDragonTaskReward:onCleanup()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
end

function GiantDragonTaskReward:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchBg, x, y) then
        self.touchType = 1
    end
    return true
end

function GiantDragonTaskReward:onTouchMoved(x, y)
end

function GiantDragonTaskReward:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchBg, x, y)==false then
        self:closeSelf()
    end
end

function GiantDragonTaskReward:onClickGet(pSender )
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self:getMgrIns():reqGetReward(2)
end

function GiantDragonTaskReward:createIcons(rwdId, rootNode, nodeOriSize)
	local iconWidth = 85
	local iconCellWidth = 100
	local rwdData = self:getMgrIns():getRewards(rwdId)
	local rewardNum = rwdData and rwdData.data and #rwdData.data
	local c_w = rewardNum * iconCellWidth
	local width = math.min(nodeOriSize.width,c_w)
	rootNode:removeAllChildren()
	local freeRwdIcons = utils.getMultiRewardNode(rwdData.data,{width,"icon_kuang.png",
			iconWidth,iconCellWidth,1,{cc.c3b(255, 255, 255),18} , 6})
	rootNode:setContentSize(width,nodeOriSize.height)
	rootNode:addChild(freeRwdIcons)
end

return GiantDragonTaskReward