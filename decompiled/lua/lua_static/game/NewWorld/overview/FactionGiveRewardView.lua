-- @Description: 纷争战场 封赏页面
local FactionGiveRewardView = class("FactionGiveRewardView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function FactionGiveRewardView:ctor(param)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionGiveRewardView.ccbi",0,nil,true)
	self:initView(param)
end

function FactionGiveRewardView:initView(param)
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.config = param
    gNotifierCenter:listen(self.m_ctrl.m_refreshPresentInfoKey, self.refreshView, self)
    self:initStaticTxt()
    self:initTableView()
    self.m_ctrl:reqPresentInfo(param.id)
    return true
end

function FactionGiveRewardView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_titleTxt, getLang('52248110')},
        {self.ui.m_bottomLabel, getLang('52248112')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

   if  tostring(self.config.id)  ~=  tostring(self.m_ctrl.mainGroup) then 
      self.ui.m_bottomLabel:setString(getLang("52248274"))
   end 
   
end

function FactionGiveRewardView:refreshView()
    local data = self.m_ctrl:getPresentInfo(self.config.id)
    local presentArray = data.presentArray

    for  _ ,v in pairs(presentArray) do 
        v.groupId =    self.config.id 
    end 
    self:setTableViewDataSource("m_listView", presentArray)

    local topPlayerInfo = {
        pic = not string.isNilOrEmpty(data.kingPic) and data.kingPic or 'g044',
    }
    local node = CCCommonUtilsForLua:makeRolePortrait(topPlayerInfo.pic)
    if node then
        node:setScale(0.8)
        self.ui.m_playerNode:removeAllChildren()
        self.ui.m_playerNode:addChild(node)
    end

    if not string.isNilOrEmpty(data.statusId) then
        local statusId = data.statusId
        local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", atoi(statusId))
        if ainfo then 
            local skinName = ainfo:call("getName")
            local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
            if avatarShow then
                self.ui.m_nameNode:removeAllChildren()
                self.ui.m_nameNode:addChild(avatarShow)
                self.ui.m_defaultNP:setVisible(false)
            end
        end
    end

    local kingName = getLang('103073')
    if not string.isNilOrEmpty(data.kingName) then
        kingName = string.join('','#',data.serverId,' ',data.kingName)
    end
    self.ui.m_playerName:setString(kingName)
end

function FactionGiveRewardView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

function FactionGiveRewardView:onEnter()
    UIComponent:call("showPopupView", 1)
end

function FactionGiveRewardView:onExit()

end

function FactionGiveRewardView:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.NewWorld.overview.FactionGiveRewardCell", 
    cc.SCROLLVIEW_DIRECTION_VERTICAL, 
    5, "FactionGiveRewardCell")
end

function FactionGiveRewardView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

return FactionGiveRewardView
