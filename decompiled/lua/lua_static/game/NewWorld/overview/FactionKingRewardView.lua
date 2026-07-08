-- @Description: 纷争战场 势力之主页面
local FactionKingRewardView = class("FactionKingRewardView", PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
-- local FactionController = require("game.NewWorld.FactionController").getInstance()

local HEIGHT_1 = 512
local HEIGHT_2 = 388
local HEIGHT_3 = 300
function FactionKingRewardView:ctor(param)
    CCLoadSprite:call("loadDynamicResourceByName", string.format("CarnivalSkin_face"))
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingRewardView.ccbi",0,nil,true,{
        'onGetClick'
    })
	self:initView(param)
end

function FactionKingRewardView:initView(param)
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.config = param
    gNotifierCenter:listen(self.m_ctrl.m_refreshClashKingRewardKey, self.refreshView, self)
    self.m_rwdListNodeSize = self.ui.m_rwdList:getContentSize()
    self.m_otherRwdId = self.config["k4"]
     
    self.m_oriPosy1 = self.ui.m_baseNode1:getPositionY()
    self.m_oriPosy2 = self.ui.m_baseNode2:getPositionY()
    self.m_oriPosy3 = self.ui.m_baseNode3:getPositionY()
    
    self.m_offset = 0
    self:initStaticTxt()
    self:initAvatar()
    self:refreshKingRewardShow()
    self.ui.m_getBtn:setVisible(false)
    if self.m_ctrl:isFactionKingInAwardState(self.config.id) then
        self.m_ctrl:reqClashKingRewardCheck()
    end
    return true
end

function FactionKingRewardView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_titleTxt, getLang('52248103')},
        {self.ui.m_titleLbl1, getLang('52248107')},
        {self.ui.m_titleLbl2, getLang('52248108')},
        {self.ui.m_titleLbl3, getLang('52248109')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
    
    if self.config.id ~=  self.m_ctrl.mainGroup  then 
        self.ui.m_titleTxt:setString(getLang('52248273')) 
    end 
  --   
end

function FactionKingRewardView:refreshView()
    if self.m_ctrl:isFactionKingInAwardState(self.config.id) then
        self.ui.m_getBtn:setVisible(true)
        if self.m_ctrl:checkHadGetReward() then
            self.ui.m_getBtn:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang('682186'))
        else
            self.ui.m_getBtn:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang('682185'))
        end
    end
end

function FactionKingRewardView:initAvatar()
    local kingdomInfo = self.m_ctrl:getFactionKingdomInfoData()
    self.m_beKing = GlobalData:call("getPlayerInfo"):getProperty("officer") == KINGDOM_KING_ID

    self.m_offset = 0


    local topPlayerInfo = {}
    local configData = self.config["k3"]
   
    if not string.isNilOrEmpty(configData) then
        local configTbl = string.split(configData,';')
        topPlayerInfo.pic = configTbl[1]
        topPlayerInfo.npavatar = {
            sid = configTbl[2],
        }
    end

    if not table.isNilOrEmpty(topPlayerInfo) then
        -- if self.m_offset > 0 then
        --     self.ui.m_baseNode2:setPositionY(self.m_oriPosy2 + self.m_offset)
        -- end
        local node = CCCommonUtilsForLua:makeRolePortrait(topPlayerInfo.pic)
        if node then
            node:setScale(0.8)
            node:setPositionY(200)
            self.ui.m_playerNode:addChild(node)
        end

        if topPlayerInfo.npavatar then
            local statusId = topPlayerInfo.npavatar.sid
            local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", atoi(statusId))
            if ainfo then 
                local skinName = ainfo:call("getName")
                local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
                if avatarShow then
                    self.ui.m_nameNode:addChild(avatarShow)
                end
            end
        end
    else
        self.ui.m_baseNode2:setVisible(false)
        self.m_offset = HEIGHT_1
    end


    self.ui.m_skinNode:removeAllChildren()


    local itemId =  self.config["k2"]
    local statusId = CCCommonUtilsForLua:getPropByIdGroup("goods", itemId, "para1")
    local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", atoi(statusId))

    if ainfo then 

        if self.m_offset > 0 then
            self.ui.m_baseNode1:setPositionY(self.m_oriPosy1 + self.m_offset)
        end

        local avatarType = ainfo:call("getAvatarType")
        local skinName = (avatarType == AvatarType_Castle or avatarType == AvatarType_Aura) 
        and ainfo:call("getOutCastleConfigName") or ainfo:call("getName")
        local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
        avatarShow:setScale(0.5)
        local x, y = avatarShow:getPosition()
        avatarShow:setPosition(x + 30, y - 24)
        self.ui.m_skinNode:addChild(avatarShow)
    else
        self.ui.m_baseNode1:setVisible(false)
        self.m_offset = self.m_offset + HEIGHT_2
        
    end

  
end

function FactionKingRewardView:refreshKingRewardShow()
    if string.isNilOrEmpty(self.m_otherRwdId) then
        self.ui.m_baseNode3:setVisible(false)
        return
    end
    self.ui.m_baseNode3:setVisible(true)
    if self.m_offset > 0 then
        self.ui.m_baseNode3:setPositionY(self.m_oriPosy3 + self.m_offset)
    end
    local rwd = GlobalData:call("getCachedRewardData", self.m_otherRwdId)
    local rwdData = arrayToLuaTable(rwd)
    if #rwdData == 0 then
        GlobalData:call("requestRewardData", self.m_otherRwdId)
        return
    end
    self:createRwdIcons(rwdData, self.ui.m_rwdList, self.m_rwdListNodeSize)

    if self.m_offset == 0 then
        self.ui.m_nodeList:removeAllChildren()
        self.m_scrollView = Utils.createScrollView(self.ui.m_nodeList)
        local contentHeight = HEIGHT_1 + HEIGHT_2 + HEIGHT_3
        local offsetTbl = {HEIGHT_1, 0, HEIGHT_1 + HEIGHT_2}
        for idx = 1, 3 do
            local tmpNode = self.ui['m_baseNode'..idx]
            tmpNode:retain()
            tmpNode:removeFromParent()
            self.m_scrollView:addChild(tmpNode)
            tmpNode:release()
            tmpNode:setPositionY(contentHeight-offsetTbl[idx])
        end
        local viewSize = self.m_scrollView:getViewSize()
        self.m_scrollView:setContentSize(cc.size(viewSize.width, contentHeight))
        Utils.reloadScrollView(self.m_scrollView)
    end
end

function FactionKingRewardView:createRwdIcons(rwdData, rootNode, nodeOriSize)
	local iconWidth = 75
	local iconCellWidth = 90
	local rewardNum = #rwdData
	local c_w = rewardNum * iconCellWidth
	local width = math.min(nodeOriSize.width,c_w)
	rootNode:removeAllChildren()
	local rwdScrollView = utils.getMultiRewardNode(rwdData,{width,"icon_kuang.png",
    iconWidth,iconCellWidth,1,{cc.c3b(255, 255, 255),18} , 6}, nil, {notShowBoxDetail = true})
	rootNode:setContentSize(width,nodeOriSize.height)
    rootNode:addChild(rwdScrollView)
    return rwdScrollView
end

function FactionKingRewardView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

function FactionKingRewardView:animCompleteHandler(event)
    local view = Drequire("game.activity.SmashGoldCoins.SmashGoldCoinsConfirm"):create(self.m_lastData,self)
    PopupViewController:addPopupView(view)
    self:initAnimAndParNode( )
end

function FactionKingRewardView:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.refreshKingRewardShow, "MSG_GET_REWARD_DETAIL_BACK")
end

function FactionKingRewardView:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function FactionKingRewardView:onGetClick()
    if self.m_ctrl:isFactionKingInAwardState(self.config.id) then
        self.m_ctrl:reqClashKingReward()
    end
end

return FactionKingRewardView
