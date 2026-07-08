--pve任务模块
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()
local PVEBuildTaskView = class("PVEBuildTaskView", function()
    return cc.Node:create()
end)

function PVEBuildTaskView:create(params)
    local view = PVEBuildTaskView.new()
    Drequire("game.PVE2023.PVEBuild.View.PVEBuildTaskView_ui"):create(view)
    if view:initNode(params) then
        return view
    end
end

function PVEBuildTaskView:initNode(params)
    self.model = params.model
    self.parent = params.parent
    self.cityIndex = params.cityIndex
    self.ui.m_lbTili:setString("X1")
    self.moduleConfig = self.model.moduleConfig
    self.buildModuleId = self.model.buildData.buildModuleId
    self.viewBtnNames = self.model:getViewBtnNames(self.buildModuleId)
    self.viewStateBtnNames = self.model:getViewStateBtnNames(self.buildModuleId)
    self.pveTaskConfig = self.model:getPveTaskConfig()
    self.isTaskCanGet = true
    self:refreshUI()
    return true
end

function PVEBuildTaskView:refreshUI()
    CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnGetTask"], getLang(self.viewBtnNames[1]))
    self.parent:fitViewHeight(80)
    self.ui.m_lbSpe4:setString(getLang("52631078"))
    if not table.isNilOrEmpty(self.pveTaskConfig) then
        self.ui.m_lbSpe1:setString(self.pveTaskConfig.name and getLang(self.pveTaskConfig.name) or "")
        local para1 = self.pveTaskConfig.para1 or ""
        local para2 = self.pveTaskConfig.para2 or ""
        self.ui.m_lbSpe2:setString(getLang(self.pveTaskConfig.desc, self.pveTaskConfig.num, para1, para2))
        self.ui.m_lbSpe3:setString(string.format("%d/%d", self.model.curTaskNum, self.model.maxTaskNum))
        self.ui.m_lbSpe3:setVisible(false)
        self:getRewardArr()   
    end

    PVEMapBuildCtl:addTimeSpr(self.ui.m_nodeItem2)
    if self.model.curTaskNum >= self.model.maxTaskNum 
    or self.model:isTaskIdHasGet() then
        self.isTaskCanGet = false
        self.ui["m_btnGetTask"]:setEnabled(false)
    end
end

function PVEBuildTaskView:onClickGetTask()
	PVEMapBuildCtl:reqTask(self.cityIndex, self.model.taskId)
    gNotifierCenter:trigger("MSG_PVEBuildCommonView_closeSelf")
end

function PVEBuildTaskView:getRewardArr()
    local rewardData = {}
    local function doRefresh() 
        local items = {}
        if atoi(self.pveTaskConfig.exp) > 0 then
            table.insert(items, 1, {
                type = 0,
                itemId = 36012557,
                num = atoi(self.pveTaskConfig.exp),
            })
        end
        
        for k, v in ipairs (rewardData) do
            if v.type == "0" then -- 装备
                local tmp = {itemId=atoi(v.value.id), type=5, num=atoi(v.value.num)}
                table.insert(items, tmp)
            else -- 道具
                local tmp = {itemId=atoi(v.value.id), type=0, num=atoi(v.value.num)}
                table.insert(items, tmp)
            end
        end
        PVEMapBuildCtl:addItemNode(self.ui.m_nodeItem1, items)
    end

    local getRwTbl = function ()
		XEvtTimer:getRewardById(self.pveTaskConfig.reward, function(rwdData)
            rewardData = rwdData
        end)
	end

	local function callback()
		if #rewardData == 0 then
			getRwTbl()
		end
        doRefresh()
    end
    getRwTbl()
    performWithDelay(self, callback, 0.5)

    -- XEvtTimer:getRewardById(self.pveTaskConfig.reward, function(rwdData)
    --     local items = {}
    --     for k, v in ipairs (rwdData) do
    --         if v.type == "0" then -- 装备
    --             local tmp = {itemId=atoi(v.value.id), type=5, num=atoi(v.value.num)}
    --             table.insert(items, tmp)
    --         else -- 道具
    --             local tmp = {itemId=atoi(v.value.id), type=0, num=atoi(v.value.num)}
    --             table.insert(items, tmp)
    --         end
    --     end
    --     PVEMapBuildCtl:addItemNode(self.ui.m_nodeItem1, items)
    -- end)
end

function PVEBuildTaskView:updateTime()
	local now = LuaController:call("getWorldTime")
    local leftTime = atoi(self.model.userCd)/1000 + atoi(self.moduleConfig.user_cd) - now 
    if leftTime > 0 then
        self.ui.m_nodeItem2:setVisible(true)
        self.ui.m_lbSpe5:setString(CC_SECTOA(leftTime))
        self.ui["m_btnGetTask"]:setEnabled(false)
    else
        self.ui.m_nodeItem2:setVisible(false)
        self.ui.m_lbSpe5:setString("")
        self.ui["m_btnGetTask"]:setEnabled(self.isTaskCanGet)
    end
end

function PVEBuildTaskView:onEnter()
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function PVEBuildTaskView:onExit()
    gNotifierCenter:ignoreScope(self)
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

return PVEBuildTaskView
