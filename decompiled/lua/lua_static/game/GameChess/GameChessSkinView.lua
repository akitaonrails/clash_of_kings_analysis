--对战棋  对战界面
local GameChessSkinView = class("GameChessSkinView", PopupBaseView)

function GameChessSkinView:create()
    local view = GameChessSkinView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "GameChess_face")
    Drequire("game.GameChess.GameChessSkinView_ui"):create(view, 0)
    if view:initView() then return view end
end

function GameChessSkinView:ctor()
    self.ctrl = require("game.GameChess.GameChessController").getInstance()
    self.curTag = 1
    self.selectChess = {}
end

function GameChessSkinView:initView()
    self:createScrollView()
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctrl.actId, "para1")
    self.itemID = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctrl.actId, "para2")
    self.libaoId = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctrl.actId, "para3")
    --self.itemID = "36007583"
   -- para1 = "1;2;3"
    self.skinIds = string.splitNSep(para1,";")
    local curSkinId = self.ctrl.curSkinId
    for i,v in ipairs( self.skinIds) do
        local data = self.ctrl.skinData[v]
        self.ui["m_lbName"..i]:setString(getLang(data.name))
        local lockNum = tonumber(data.lockNum)
        self.ui["m_sprItem"..i]:setVisible(lockNum > 0 and data.isUnlock==false)
        self.ui["m_lbItemNum"..i]:setVisible(lockNum > 0 and data.isUnlock==false)
        self.ui["m_lbItemNum"..i]:setString(data.lockNum)
        self.ui["m_sprLock"..i]:setVisible(not data.isUnlock)
        
        if  curSkinId == v then
            self.curTag =  i
        end
    end
    self.ui.m_lbAllNum:setString(getToolCount(self.itemID))
   
     return true
end
function GameChessSkinView:createScrollView()
    self.scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_nodeScroll:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
	self.scrollView:setViewSize(viewSize)
	self.scrollView:setPosition(CCPoint(0,0))
	self.scrollView:setScale(1.0)
	self.scrollView:ignoreAnchorPointForPosition(true)
	self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.scrollView:setClippingToBounds(true)
	self.scrollView:setBounceable(false)
	self.ui.m_nodeScroll:addChild(self.scrollView)  
    self.ui.m_node:removeFromParent()
    self.scrollView:addChild(self.ui.m_node)
    local contentSize = self.ui.m_node:getContentSize()
    self.scrollView:setContentSize(contentSize)
	self.scrollView:setContentOffset(cc.p(0, viewSize.height - contentSize.height))

    self.scrollView:setTouchEnabled(contentSize.height > viewSize.height)	
end
function GameChessSkinView:onEnter()
    self:setTitleName(getLang("52045203"))
    self:refreshUI()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end
function GameChessSkinView:payFinished()
    self.ui.m_lbAllNum:setString(getToolCount(self.itemID))
end
function GameChessSkinView:onExit()
  
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function GameChessSkinView:refreshUI()
    local selectId =   self.skinIds[self.curTag]
    local skinData = self.ctrl.skinData[selectId]
   --对战皮肤
    self.ui.m_sprHeadK:setSpriteFrame(CCLoadSprite:call("getSF",  skinData.headK .. ".png"))
    self.ui.m_sprbg1:setSpriteFrame(CCLoadSprite:call("getSF",  skinData.bgMy .. ".png"))
    self.ui.m_sprbg2:setSpriteFrame(CCLoadSprite:call("getSF",  skinData.bgEnemy .. ".png"))
    --棋子皮肤
    local index = 0
    for k,v in pairs(self.ctrl.chessPieceXml) do
        index = index + 1
        if not self.selectChess[index] then
            v.skinId = selectId
            local chess = Drequire("game.GameChess.GameChessPieceCell"):create(v)
            
            self.ui.m_nodeChess:addChild(chess)
          
            chess:setPosition(ccp((index-1)*74,0))
            self.selectChess[index] = chess
        end
      
        self.selectChess[index]:refreshChessSkin(selectId)
    end
    ---皮肤
    self.ui["m_sprSelect"..self.curTag]:setVisible(true)
    --锁
    self.ui["m_sprLock"..self.curTag]:setVisible(not skinData.isUnlock)
    self.ui.m_lbAllNum:setString(getToolCount(self.itemID))
    self.ui["m_lbItemNum"..self.curTag]:setVisible(not skinData.isUnlock)
    self.ui["m_sprItem"..self.curTag]:setVisible(not skinData.isUnlock)
   
end
function GameChessSkinView:onClickBtnChange()
    local curSkinId = self.ctrl.curSkinId
    local selectId = self.skinIds[self.curTag]
    local skinData = self.ctrl.skinData[selectId]
   
    if skinData.isUnlock then
        if curSkinId ~= selectId then
            --请求切换皮肤
            self.ctrl:reqChangeSkin(selectId,function()
                self:refreshUI()
           end)
        end
    else
        --没解锁 跳转礼包
        if getToolCount(self.itemID) >= tonumber(skinData.lockNum) then
            self.ctrl:reqChangeSkin(selectId,function()
                 self:refreshUI()
            end)
        else
            --跳转礼包
            self:onClickBtnLock()
        end
    end
end
function GameChessSkinView:onClickBtn(pSender, event)
    local tag = pSender:getTag()
    if tag > 3 or tag < 1 then return end
    if self.curTag ~= tag then
        self.ui["m_sprSelect"..self.curTag]:setVisible(false)
        self.curTag  = tag
        self:refreshUI()
    end
end
function GameChessSkinView:onClickBtnLock()
   --跳转礼包
   if self.libaoId ~= "" then
      CCCommonUtilsForLua.jumpToTarget(116,self.libaoId)
   end
end

return GameChessSkinView
