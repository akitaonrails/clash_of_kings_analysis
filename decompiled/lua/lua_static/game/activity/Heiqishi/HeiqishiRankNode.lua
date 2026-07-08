---黑骑士排行榜
local  HeiqishiCtl = require("game.activity.Heiqishi.HeiqishiCtl").getInstance()
local HeiqishiRankNode = class("HeiqishiRankNode", cc.Node)
local RANK_TYPE={
   USER = 1,--个人排行榜
   ALLIANCE = 2,--联盟排行榜
}

function HeiqishiRankNode:ctor(size)
    self.size = size
    self.rankType = RANK_TYPE.USER
    self.isRequest = {}--是否请求奖励信息
end
function HeiqishiRankNode:create(size)
    local view = HeiqishiRankNode.new(size)
    CCLoadSprite:call("loadDynamicResourceByName", "AllServerRank_face")
    Drequire("game.activity.Heiqishi.HeiqishiRankNode_ui"):create(view, 0,size)
    if view:initNode() then return view end
end
function HeiqishiRankNode:initNode()
    self:reqData()
    return true
end

function HeiqishiRankNode:reqData()
    if self.rankType == RANK_TYPE.USER then
        HeiqishiCtl:reqUserRankData()
    else
        HeiqishiCtl:reqAllianceRankData()
    end

end
function HeiqishiRankNode:getRewardData(rankType)
    local rewardIdStr = {"para2","para1"}
	if not self.m_rewardIdTab then
		self.m_rewardIdTab = {}
    end
   
    if  self.m_rewardIdTab[rankType] then
        return  self.m_rewardIdTab[rankType]
    end
    self.m_rewardIdTab[rankType] = {}
    local rewardId = rewardIdStr[rankType]
    local reward = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", "57002", rewardId)
   
    local rwdTab = string.split(reward, "|")
    for i = 1, #rwdTab do
        local rwdItem = string.split(rwdTab[i], ";")
        if #rwdItem >= 2 then
            local rwdIdx = string.split(rwdItem[1], "-")
            if #rwdIdx >= 2 then
                self.m_rewardIdTab[rankType][i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[2]), rewardId = rwdItem[2]}
            elseif #rwdIdx >= 1 then
                self.m_rewardIdTab[rankType][i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[1]), rewardId = rwdItem[2]}
            end
           
        end
    end
    return self.m_rewardIdTab[rankType]
end
function HeiqishiRankNode:onSwitchBtnClick()
    self.rankType =  self.rankType == RANK_TYPE.USER and RANK_TYPE.ALLIANCE or RANK_TYPE.USER
    self:reqData()
end
function HeiqishiRankNode:openRewardView()
    local rewardIdTab = self:getRewardData(self.rankType)
 
    local rewardTab = {}
    local index = 0
    local idx = self.touchRank or 1
    local list = {}
    for i = 1, #(rewardIdTab or {}) do
		local left = rewardIdTab[i].left
		local right = rewardIdTab[i].right
		if left <= idx and idx <= right then
			index = #rewardTab
		end
		local titleStr = ""
		if left ~= right then
			titleStr = getLang("221119", tostring(left), tostring(right))
		else
			titleStr = getLang("221121", tostring(left))
		end
		rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
		local rwd = GlobalData:call("getCachedRewardData", rewardIdTab[i].rewardId)
      
        local rwdData = arrayToLuaTable(rwd)
        if table.isNilOrEmpty(rwdData) then
           table.insert(list,rewardIdTab[i].rewardId)
        end
		
		for _, v in pairs(rwdData) do
			rewardTab[#rewardTab + 1] = v
		end
	end
   
    if #list > 0 and not self.isRequest[self.rankType] then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
        self.isRequest[self.rankType] = true
        return
    end
    local titleName = getLang("3200031")
	local tipsDes = getLang("221122")
	self:showRewardView(rewardTab, index, titleName, tipsDes)
end
function HeiqishiRankNode:showRewardView(rewardTab, index, titleName, tipsDes)
	local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(rewardTab, index, titleName, tipsDes)
	PopupViewController:call("addPopupView", view)
end

function HeiqishiRankNode:onRewardButtonClick(pSender)
    local tag = pSender:getTag()
    if tag < 1 and tag > 3 then
        return
    end
   self.touchRank= tag
    self:openRewardView()
end
function HeiqishiRankNode:refreshUI()
    local listData =  self.rankType == RANK_TYPE.USER and HeiqishiCtl.useRankData.list or HeiqishiCtl.allianceRankData.list
   
    if table.isNilOrEmpty(listData)  then
		LuaController:flyHint("", "", getLang("138130")) -- 138130=暂无记录
    end
    local list = {}
    for i,v in ipairs(listData) do
        if tonumber(v.killCount) > 0 then
            table.insert(list,v)
        end
    end
   table.sort(list,function(a,b)
    return tonumber(a.rank) < tonumber(b.rank)
   end)
    --前三名
    for i=1,3 do
        local info = list[i]
        self.ui["m_headNode"..i]:removeAllChildren()
        self.ui["m_nameLabel"..i]:setString("")
        self.ui["m_powerLabel"..i]:setString("")
        self.ui["m_serverLabel"..i]:setString("")
        if info then
           if info.pic then
                local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, info.pic, info.picfraId, info.picVer, 68)
                self.ui["m_headNode"..i]:addChild(headIcon)
            else
                local flag = AllianceFlagPar:call("create", info.icon..".png")
                flag = tolua.cast(flag, "cc.Node")
                flag:setScale(68/flag:getContentSize().width)
                self.ui["m_headNode"..i]:addChild(flag)
            end
            --联盟旗帜
            local name = self.rankType == RANK_TYPE.USER and table.concat{"(",info.abbr,")",info.name} or info.abbr
            self.ui["m_nameLabel"..i]:setString(name)
            self.ui["m_powerLabel"..i]:setString(info.killCount)
            self.ui["m_serverLabel"..i]:setString(getLang("110023",info.serverId))
        end
    end
    --标题
    local titleName = {"115825","52666505"}
    self.ui.m_tNameLabel:setString(getLang(titleName[self.rankType]))
    local titleScore = {"140096","105003"}
    self.ui.m_tPowerLabel:setString(getLang(titleScore[self.rankType]))
    local rankTitle = {"52666503","52666504"}
    self.ui.m_titleLabel:setString(getLang(rankTitle[self.rankType]))
    --切换按钮
    local iconName = {"Heiqishi_rank_geren","Heiqishi_rank_lianmeng"}
    local sf = CCLoadSprite:call("getSF", iconName[self.rankType]..".png")
    if sf then
        self.ui.m_sprSwitchRank:setSpriteFrame(sf)
    end
   
    --其他排行列表
    local len =  #list
  
    local rankData = {}
    -- --筛选我自己的排行
    -- if len > 10 then
    --     for i=10,len do
    --         local info = list[i]
    --         if info.own or info.uid == PlayerInfoController:getUid() then
    --             --我自己的排行
    --             local name = self.rankType == RANK_TYPE.USER and table.concat{"(",info.abbr,")",info.name} or info.abbr
    --             info.name = name
    --             info.boxClickCallBack = function ()
    --                 self.touchRank = tonumber(info.rank)
    --                 self:openRewardView()
    --             end
    --             table.insert(rankData,info)
    --         end
    --     end
    -- end
    --前10名
    for i=4,10 do
        local info = list[i]
        if info then
            local name = self.rankType == RANK_TYPE.USER and table.concat{"(",info.abbr,")",info.name} or info.abbr
            info.name = name
            info.boxClickCallBack = function ()
                self.touchRank = tonumber(info.rank)
                self:openRewardView()
            end
            table.insert(rankData,info)
        end
    end
    
    self.ui:setTableViewDataSource("m_tableNode",rankData)
    
    
end
function HeiqishiRankNode:onEnter()
    gNotifierCenter:listen("MSG_HEIQISHI_RANK_INFO", self.refreshUI, self)
    registerScriptObserver(self, self.openRewardView, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
function HeiqishiRankNode:onExit()
    gNotifierCenter:ignore("MSG_HEIQISHI_RANK_INFO", self.refreshUI, self)
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
return HeiqishiRankNode