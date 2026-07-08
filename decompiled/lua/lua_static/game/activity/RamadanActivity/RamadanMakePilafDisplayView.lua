local RamadanMakePilafDisplayView = class("RamadanMakePilafDisplayView", function()
	return PopupBaseView:create()
end)

RamadanMakePilafDisplayView.__index = RamadanMakePilafDisplayView
local MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()
 
function RamadanMakePilafDisplayView:create(actId)
	local view = RamadanMakePilafDisplayView.new()
	Drequire("game.activity.RamadanActivity.RamadanMakePilafDisplayView_ui"):create(view, 0)
	if view:initView(actId) then
		return view
	end
end

function RamadanMakePilafDisplayView:initView(actId)
    self.actId = actId
    local para14 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", actId, "para14")
    local tbl = string.split(para14, "|")
    if tbl[2] and tbl[1] ~= "" then
        self.ui.m_descLabel:setString(getLang(tbl[1]))
    end
    if tbl[2] and tbl[2] ~= "" then
        self.ui.m_pLabelTTF69:setString(getLang(tbl[2]))
    end
    if actId == "57481" then
        ---制作饺子
        self.ui.m_titleLabel1:setString(getLang("681623"))
        self.ui.m_titleLabel2:setString(getLang("681622"))
        self.ui.m_titleLabel3:setString(getLang("681621"))

    end
	self:updateView()
	return true
end

function RamadanMakePilafDisplayView:updateView()
	-- dump("RamadanMakePilafDisplayView:updateView+++")
	local data = MakeController:getData(self.actId)
    if data and data.tblRwdInfos then
        local k = 1
        for _, info in pairs(data.tblRwdInfos) do
            if info then
                if k == 4 then
                    break;
                end
                if k~=4 then
                    for k,v in pairs(info) do 
                        v.scale = 1.2
                        v.posy = 34
                    end
                end
                self.ui:setTableViewDataSource("m_listTableView"..k, info)
            end
            k = k+1
        end
    end
end

function RamadanMakePilafDisplayView:updateRwds(ref)
	local data = MakeController:getData(self.actId)
	local needRefresh = false
	if ref and data and data.tblScoreRwdIds then 
    	local rwdId = ref:getCString()
    	for i, id in pairs(data.tblScoreRwdIds) do
	        if rwdId == id then
	            local rwd = GlobalData:call("getCachedRewardData", rwdId)
	            data.tblRwdInfos[i] = arrayToLuaTable(rwd)
	            needRefresh = true
	            break
	        end
	    end
	    if rwdId == data.basicRwdId then 
	        needRefresh = true
	        local rwd = GlobalData:call("getCachedRewardData", rwdId)
	        data.tblRwdInfos[4] = arrayToLuaTable(rwd)
	    end
    end
    if needRefresh then 
    	self:updateView()
    end
end

function RamadanMakePilafDisplayView:onEnter()
    registerScriptObserver(self, self.updateView, MakeController.CakeRewardMsg)
    registerScriptObserver(self, self.updateRwds, MSG_GET_REWARD_DETAIL_BACK)
    MakeController:reqCakeRewards(self.actId)
end

function RamadanMakePilafDisplayView:onExit()
    unregisterScriptObserver(self, MakeController.CakeRewardMsg)
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function RamadanMakePilafDisplayView:onCloseButtonClick()
	self:call("closeSelf")
end

return RamadanMakePilafDisplayView