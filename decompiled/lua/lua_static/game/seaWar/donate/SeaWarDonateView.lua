-- 新海域捐献界面
local SeaWarDonateView = class( "SeaWarDonateView", 
	function() return PopupBaseView:create() end)

local btnTitle = {
    "169855",
    "104904",
    "104903",
    "104902",
    "103702"
}

function SeaWarDonateView:create()
	local view = SeaWarDonateView.new()
	Drequire("game.seaWar.donate.SeaWarDonateView_ui"):create(view, 1)
	view:initView()
	return view
end

function SeaWarDonateView:ctor()
    self.ctrl = require("game.seaWar.donate.SeaWarDonateController").getInstance()
    self.alldonateItems = {}
    self.donateItems = {}
end

function SeaWarDonateView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
	TableViewSmoker:createView(self.ui, "m_ItemTV", "game.seaWar.donate.SeaWarDonateCell", 1, 3, "TroopsTranningDonateCell")
	TableViewSmoker:createView(self.ui, "m_donateTV", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function SeaWarDonateView:initView()
    for k=1, 5 do
        self.ui["m_tabLabel" .. k]:setString(getLang(btnTitle[k]))
    end

    self.allData = {
        [1] = {
            dialog1 = "80000216",
            dialog2 = "80000215",
            score = 0,
            num = 0,
            cNum = 1,
            donateItemConfig = {}
        },
        [2] = {
            dialog1 = "80000218",
            dialog2 = "80000217",
            score = 0,
            num = 0,
            cNum = 1,
            donateItemConfig = {}
        }
    }
    self.subTabItemConfig = {[2]={},[3]={},[4]={},[5]={}}
    self.tabIndex = 1
    self.bagIndex = 1
    self.dataBack = false
    self.itemTvViewSize = self.ui.m_ItemTV:getViewSize()
    self.ctrl:reqInfo()
    
    return true
end

function SeaWarDonateView:getDataBack()
    local tmpIndex = self.tabIndex
    self.tabIndex = nil
    self.dataBack = true
    self:getAlldonateItems()
    self:setAllData()
    self:refreshView(tmpIndex)
end

function SeaWarDonateView:getAlldonateItems()
    self.allData[1].donateItemConfig = {}
    self.allData[2].donateItemConfig = {}
    
    local dataList = ToolController:call("getInstance"):getProperty("m_allTools")
    for i = 1, #dataList do
        local tmpToolId = dataList[i]
        local info = ToolController:call("getToolInfoByIdForLua", tmpToolId)
        if info:call("getCNT") > 0 
        and self.ctrl.normalNoDonateItem[tostring(tmpToolId)] == nil then
            local main_num = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(tmpToolId), "main_num")
            self.allData[1].donateItemConfig[tostring(tmpToolId)] = 1
            if main_num == "10" then
                self.subTabItemConfig[2][tostring(tmpToolId)] = 1
            elseif main_num == "20" then
                self.subTabItemConfig[3][tostring(tmpToolId)] = 1
            elseif main_num == "30" then
                self.subTabItemConfig[4][tostring(tmpToolId)] = 1
            elseif main_num == "40" then
                self.subTabItemConfig[5][tostring(tmpToolId)] = 1
            end
        end
    end
    
    self.allData[2].donateItemConfig = self.ctrl.donateItemConfig
end

function SeaWarDonateView:setAllData()
    self.allData[1].score = self.ctrl.lscore
    self.allData[1].num = self.ctrl.lnum
    self.allData[1].cNum = self.ctrl.clnum

    self.allData[2].score = self.ctrl.hscore
    self.allData[2].num = self.ctrl.hnum
    self.allData[2].cNum = self.ctrl.chnum

    self:createScorePro()
end

function SeaWarDonateView:getScore()
    local data = self.allData[self.tabIndex]
    local donateItemConfig = data.donateItemConfig
    local cNum = data.cNum
    local score = 0
    if not table.isNilOrEmpty(self.donateItems) then
        for i,v in ipairs(self.donateItems) do
            score = score + donateItemConfig[v.itemId]*v.num / cNum
        end
    end
    local scoreStr = string.format("%.2f",tonumber(score))
    return scoreStr
end

function SeaWarDonateView:refreshUI()
    local data = self.allData[self.tabIndex]
    local score = atoi(string.format("%.2f",atoi(data.score)))
    local num = data.num
    local str1 = data.dialog1
    local str2 = data.dialog2
    local donateItemConfig = data.donateItemConfig
    self.ctrl:setNowTabDonateItemConfig(donateItemConfig, data.cNum)
    self:refreshDonateItems()

    self.donateItems = {}
    self.ctrl:setDonateItems(self.donateItems)
    self.ui:setTableViewDataSource("m_donateTV",self.donateItems)
    
    -- self.ui.m_lbMyDonate:setString(getLang("52145716", CC_ITOA_K(score)))
    self.ui.m_lbScore:setString(getLang("80000219",self:getScore()))

    self.ui.m_lblPoints1:setString(getLang(str1,  CC_ITOA_K(score))) 
    self.ui.m_lblPoints2:setString(getLang(str2,  CC_ITOA_K(num))) 
    self.ui.m_btnDonate:setEnabled(#self.donateItems > 0)
    self.ui.m_btnCancel:setEnabled(#self.donateItems > 0)
end

function SeaWarDonateView:refreshDonateItems()
    self.alldonateItems = {}
    local i = 0
    local donateItemConfig = {}
    if self.tabIndex ~= 2 and self.bagIndex ~= 1 then
        donateItemConfig = self.subTabItemConfig[self.bagIndex]
    else
        donateItemConfig = self.allData[self.tabIndex].donateItemConfig
    end
    for k,v in pairs(donateItemConfig) do
        i = i +1
        local index = math.floor((i- 1) / 5) + 1
        if not self.alldonateItems[index] then
            self.alldonateItems[index] = {}
        end
        
        table.insert(self.alldonateItems[index],k)
    end
    self.ui:setTableViewDataSource("m_ItemTV",self.alldonateItems)
end

function SeaWarDonateView:createScorePro()
    self.ui.m_nodeProcess:removeAllChildren()
    local _view = Drequire("game.CommonPopup.CommonProgressView").create(self.ctrl.rewardConfig, 600)
    self.ui.m_nodeProcess:addChild(_view)
end

function SeaWarDonateView:refreshView(tabIndex)
	if (self.tabIndex and self.tabIndex == tabIndex)
    or self.dataBack == false then
		return
	end
	self.tabIndex = tonumber(tabIndex) or 1

	self.ui.m_btnMainTab1:setEnabled(self.tabIndex ~= 1)
	self.ui.m_btnMainTab2:setEnabled(self.tabIndex ~= 2)
    self.ui.m_nodeBagHead:setVisible(self.tabIndex == 1)

    if self.tabIndex == 1 then
        self.bagIndex = nil
        self:refreshOwnBagView(1)
        self.ui.m_ItemTV:setViewSize(cc.size(self.itemTvViewSize.width, self.itemTvViewSize.height - 140)) 
    else
        self.ui.m_ItemTV:setViewSize(self.itemTvViewSize) 
    end

    self:refreshUI()
end

function SeaWarDonateView:refreshOwnBagView(bagIndex)
    if self.bagIndex and self.bagIndex == bagIndex then
		return
	end
	self.bagIndex = tonumber(bagIndex) or 1

	self.ui.m_btnTab_1:setEnabled(self.bagIndex ~= 1)
	self.ui.m_btnTab_2:setEnabled(self.bagIndex ~= 2)
    self.ui.m_btnTab_3:setEnabled(self.bagIndex ~= 3)
	self.ui.m_btnTab_4:setEnabled(self.bagIndex ~= 4)
    self.ui.m_btnTab_5:setEnabled(self.bagIndex ~= 5)
    self:refreshDonateItems()
end

function SeaWarDonateView:onClickBtnMainTab(pSender)
	local tag = pSender:getTag()
	self:refreshView(tag)
end

function SeaWarDonateView:onClickSubBtn(pSender, event)
	local tag = pSender:getTag()
	self:refreshOwnBagView(tag)
end

function SeaWarDonateView:onClickDonate()
    local donatestr = ""
     for i,v in ipairs(  self.donateItems) do
         donatestr = table.concat( {donatestr,v.itemId,";",v.num} )
         if i < #self.donateItems then
            donatestr= donatestr.. "|"
         end
     end
     if donatestr ~= "" then
        self.ui.m_btnDonate:setEnabled(false)
        local type = self.tabIndex == 1 and "sa_c_l" or "sa_c_h"
        self.ctrl:reqDonate(donatestr, type)
        self.donateItems = {}
        self.ctrl:setDonateItems(self.donateItems)
     end
end

function SeaWarDonateView:onClickCancel()
    self.donateItems = {}
    self.ctrl:setDonateItems(self.donateItems)
    self.ui.m_btnDonate:setEnabled(#self.donateItems > 0)
    self.ui.m_btnCancel:setEnabled(#self.donateItems > 0)
    self.ui:setTableViewDataSource("m_donateTV",self.donateItems)
    self.ui.m_lbScore:setString(getLang("80000219",0))
    self.ui:setTableViewDataSource("m_ItemTV",self.alldonateItems)
end

function SeaWarDonateView:selectDonateItemCallBack(ref)
    if not ref then return end
    local data =  dictToLuaTable(ref)
    local item = {type = 0,quiz = 1,itemId = data.itemId,num = data.num}
    local isHave = false
    for i,v in ipairs(self.donateItems) do
        if v.itemId == data.itemId then
            v.num = v.num + data.num
            isHave = true
            break
        end
    end
    if isHave ==  false then
        table.insert(self.donateItems,item)
    end
    self.ctrl:setDonateItems(self.donateItems)
    self.ui.m_lbScore:setString(getLang("80000219",self:getScore()))
    self.ui:setTableViewDataSource("m_donateTV",self.donateItems)
    self.ui.m_btnDonate:setEnabled(#self.donateItems > 0)
    self.ui.m_btnCancel:setEnabled(#self.donateItems > 0)
end

function SeaWarDonateView:onEnter(  )
    self:setTitleName(getLang("250016"))
    registerScriptObserver(self, self.selectDonateItemCallBack, "SeaWarDonate_select")
    registerScriptObserver(self, self.getDataBack, "SeaWarDonate_refresh")
end

function SeaWarDonateView:onExit(  )
    unregisterScriptObserver(self, "SeaWarDonate_refresh")
    unregisterScriptObserver(self, "SeaWarDonate_select")
end

function SeaWarDonateView:onClickInfo()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("80000221"))
    PopupViewController:addPopupView(view)
end

return SeaWarDonateView