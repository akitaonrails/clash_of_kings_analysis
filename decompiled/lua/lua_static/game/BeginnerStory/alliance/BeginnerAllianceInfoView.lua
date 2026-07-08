

local BeginnerAllianceInfoView = class("BeginnerAllianceInfoView", PopupBaseView)


function BeginnerAllianceInfoView:create(info)
    dump(info)
	local view = BeginnerAllianceInfoView.new()
    Drequire("game.BeginnerStory.alliance.BeginnerAllianceInfoView_ui"):create(view, 0)
	if (view:initView(info)) then
		return view
	end
end

function BeginnerAllianceInfoView:initView(info)

    self:setTitleName(getLang("2000372"))

    dump(info)

    local str = "(" .. info.shortName .. ")" .. info.name

    self.ui.m_nameTxt:setString(str)
    self.ui.m_leaderTxt:setString( info.leader )
    self.ui.m_membersTxt:setString(string.format("%d/%d", info.currentNum, info.maxNum))
    self.ui.m_powerTxt:setString( CC_CMDITOA(info.totalForce) )
    self.ui.m_language:setString(getLang("115600"))
    self.ui.m_propTitle:setString(getLang("52052002"))
    self.ui.m_resourceTitle:setString(getLang("134114"))
    
    local icon = info.getAllianceIcon
	local flag = AllianceFlagPar:call("create", icon)
	flag = tolua.cast(flag, "cc.Node")
	self.ui.m_allianceIcon:addChild(flag, 0, 444)

    self.ui.m_mailTxt:setString(getLang("115031"))
    self.ui.m_inviteTxt:setString(getLang("115875"))
    self.ui.m_memberTxt:setString(getLang("115266"))
    self.ui.m_managerTxt:setString(getLang("170064"))

    local data = {}
    data.name = "115206" --"联盟商店"
    data.icon = "allianceShop"
    local list = {}
    table.insert(list, data)

    self.ui:setTableViewDataSource("m_btnList",list)

    return true
end

function BeginnerAllianceInfoView:onClick1()

end

function BeginnerAllianceInfoView:onClick2()

end

function BeginnerAllianceInfoView:onClick3()

end

function BeginnerAllianceInfoView:onClick4()

end

return BeginnerAllianceInfoView