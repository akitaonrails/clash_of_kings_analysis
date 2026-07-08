---王者归来 认证码界面
local KingReturnConfirmView = class("KingReturnConfirmView", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")


function KingReturnConfirmView:ctor(createView,ctl) 
    self.controller = ctl
   
    CCLoadSprite:call("loadDynamicResourceByName", "king_return_face1")
    Drequire("game.activity.toNewServer.KingReturnConfirmView_ui"):create(self, 0,createView)

   
end

function KingReturnConfirmView:create(createView,ctl)

	local node = KingReturnConfirmView.new(createView,ctl)
	
	if node:initNode() then return node end
end

function KingReturnConfirmView:initNode( )	
	 --描述
  
   -- self:createDesc(getLang("45005686"))
    
    self.controller:reqUIData()
    return true
end
function KingReturnConfirmView:createDesc(desc)
    if not self.ui.m_nodeDesc then return end
    self.scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_nodeDesc:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    self.scrollView:setViewSize(viewSize)
    self.scrollView:setPosition(CCPoint(0,0))
    self.scrollView:setScale(1.0)
    self.scrollView:ignoreAnchorPointForPosition(true)
    self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.scrollView:setClippingToBounds(true)
    self.scrollView:setBounceable(true)
    self.ui.m_nodeDesc:addChild(self.scrollView)  
    
    self.ui.m_lbDesc:setString(desc)
    self.ui.m_lbDesc:removeFromParent()
   
    self.scrollView:addChild(self.ui.m_lbDesc)
    self.scrollView:setContentSize(self.ui.m_lbDesc:getContentSize())
	self.scrollView:setContentOffset(cc.p(0, viewSize.height - self.ui.m_lbDesc:getContentSize().height))

end
function KingReturnConfirmView:createBg()
    self.ui.m_nodePic:removeAllChildren()

    local spr = getSafeSprite(self.uiData.bg, "kingRoad_picBG2.png")      
      spr:setAnchorPoint(cc.p(0.5,1))
     -- CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 116, true)
    self.ui.m_nodePic:addChild(spr) 
end
function KingReturnConfirmView:refreshUI()
   
    self.ui.m_lbCode:setString(self.controller.code or "")
end
function KingReturnConfirmView:onClickBtnCopy()
    
    CCDeviceForLua:call("clipboardSetText",self.controller.code)
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("105078")) -- 105078=复制完成
end
function KingReturnConfirmView:onClickBtnGo()
    self.controller:reqEnterNewServer()
end

function KingReturnConfirmView:onEnter( )
	registerScriptObserver(self, self.refreshUI, "KingReturnConfirmView_refresh")
   
end

function KingReturnConfirmView:onExit( )
    unregisterScriptObserver(self, "KingReturnConfirmView_refresh")

end
return KingReturnConfirmView
