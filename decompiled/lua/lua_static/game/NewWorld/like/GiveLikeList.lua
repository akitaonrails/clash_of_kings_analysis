local GiveLikeList = class("GiveLikeList",
	function() 
		return PopupBaseView:create()
	end
)
GiveLikeList.__index = GiveLikeList

function GiveLikeList:create(powerKing)
    local view = GiveLikeList.new()
	Drequire("game.NewWorld.like.GiveLikeList_ui"):create(view, 0)
	if view:initView(powerKing) then
		return view
	end
end

function GiveLikeList:initView(powerKing)
    self.m_ctrl = require("game.NewWorld.like.GiveLikeController").getInstance()
    gNotifierCenter:listen(self.m_ctrl.faction_givelike_history, self.parseData, self)
    if self.m_ctrl:getPresentHistory() then
        self.m_ctrl:reqPresentHistory()
    end

    self.ui.m_titleTxt:setString(getLang("52248120"))
    self.ui.m_seasonTxt:setString(getLang("52248121") .. getLang("52248122",powerKing.kingSeasonId))

    --领主半身像
    local node = CCCommonUtilsForLua:makeRolePortrait(powerKing.kingHeadIcon)
    if node then
        node:setScale(0.6)
        self.ui.m_playerNode:removeAllChildren()
        self.ui.m_playerNode:addChild(node)
    end

    --铭牌
    if not string.isNilOrEmpty(powerKing.avatarId) then
        local statusId = powerKing.avatarId
        local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", atoi(statusId))
        if ainfo then 
            local skinName = ainfo:call("getName")
            local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
            if avatarShow then
                self.ui.m_nameNode:addChild(avatarShow)
                self.ui.m_defaultNP:setVisible(false)
            end
        end
    end

    --名字
    if powerKing.kingServer and powerKing.kingName then
        local name = "#" .. powerKing.kingServer .. " " .. powerKing.kingName
        self.ui.m_playerName:setString(name)
    end
    return true
end

function GiveLikeList:parseData()
    local presentHistory = self.m_ctrl:getPresentHistory()
    local powerKings = presentHistory.powerKings
   
    
    if #powerKings >1 then 
        table.sort(powerKings,function(a,b)
            return tonumber(a.seasonId) < tonumber(b.seasonId) 
        end
        )
    end 

    if not table.isNilOrEmpty(powerKings) then
        table.reverse(powerKings)
        self.ui:setTableViewDataSource("m_listTableView", powerKings)
    end
end

function GiveLikeList:onEnter()
    UIComponent:call("showPopupView", 1)
end

function GiveLikeList:onExit()
    gNotifierCenter:ignoreScope(self)
end

function GiveLikeList:onClickTips()
	local params = {}
    params.title = getLang("138056")
    params.info = GlobalDataCtr.checkIsGreenServer() and getLang("52248092") or getLang("52248012")
    local view = Drequire("game.NewWorld.FactionInfoView"):create(params)
    PopupViewController:addPopupView(view)
end

return GiveLikeList