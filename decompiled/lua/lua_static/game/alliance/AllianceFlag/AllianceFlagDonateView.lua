-- 联盟旗帜 捐献
local AllianceFlagDonateView = class("AllianceFlagDonateView", function( )
	  return PopupBaseView:create()
end)


function AllianceFlagDonateView:ctor(data)
    self.ctrl = require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance()
    self.data = data   
end

function AllianceFlagDonateView:create(data)
	local view = AllianceFlagDonateView.new(data)
	Drequire("game.alliance.AllianceFlag.AllianceFlagDonateView_ui"):create(view, 0)
	if view:initNode(data) then return view end
end

function AllianceFlagDonateView:initNode( info)
    registerTouchHandler(self)	  
	self.ctrl = require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance()
	local size = self.ui.m_nodeBg:getContentSize()
	self.clipNode = CCClipNode:call("create", size.width, size.height)
	self.clipNode  = tolua.cast(self.clipNode , "cc.Node")
	self.ui.m_nodeBg:addChild(self.clipNode)
	self.ui.m_sprBG:removeFromParent()
	self.clipNode:addChild(self.ui.m_sprBG)
	self.ui.m_sprBG:setPosition(ccp(size.width/2,size.height/2))

   --local  data = {info.res,info.resMax,info.itemArr,info.itemMax}
	self.sliderdata = {}
	if not table.isNilOrEmpty(info.resMax) then
         for k,v in pairs(info.resMax) do
         	local pic = CCCommonUtilsForLua:call("getResourceIconByType", tonumber(k))
         	local name = CCCommonUtilsForLua:call("getResourceNameByType", tonumber(k))
			local cnt = CCCommonUtilsForLua:call("getCurResourceByType", k) 
            local need = math.max(tonumber(v) - tonumber(info.res[k]),0)
            local max = math.min(cnt,need)
            table.insert(self.sliderdata,{pic = pic,name = name,max = max,min = 0,itemId})
           
         end
			
	end
   
	if not table.isNilOrEmpty(info.itemMax) then
		for k,v in pairs(info.itemMax) do
         	local pic = CCCommonUtilsForLua:call("getPropById", k, "icon")..".png"
         	local name = getLang(CCCommonUtilsForLua:call("getPropById", k, "name"))
			local cnt = getToolCount(k)
            local need = math.max(tonumber(v) - tonumber(info.itemArr[k] or 0),0)
            local max = math.min(cnt,need)
            table.insert(self.sliderdata,{pic = pic,name = name,max = max,min = 0,id = k})
         end
			
	end
	
    self.ui:setTableViewDataSource("m_tbView", self.sliderdata)
	
	return true
end

function AllianceFlagDonateView:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end


function AllianceFlagDonateView:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		self:onClickClose()
	end
end

function AllianceFlagDonateView:onDonateClick( ... )
	local info = self.data
	local function createParam(list,maxList)
		if  table.isNilOrEmpty(maxList) then
			return nil
		end
		local itemObj = CCDictionary:create()
		if not table.isNilOrEmpty(maxList) then
			for key, value in pairs(maxList) do
				local num = self.ctrl.donateNum[key] or 0
				itemObj:setObject(CCString:create(num), key)
				self.ctrl.donateNum[key] = 0
			end
		end
		
		return itemObj
	 end
   local itemObj = createParam(info.itemArr,info.itemMax)
   local resObj = createParam(info.res,info.resMax)
	
   self.ctrl:reqDonate(info.iconId,itemObj,resObj)
   PopupViewController:call("removePopupView", self)
end 


function AllianceFlagDonateView:onCancleClick( ... )
	
	PopupViewController:call("removePopupView", self)
end 

function AllianceFlagDonateView:onEnter( ... )
	-- body	
	--registerScriptObserver(self, self.getRewardBack, 'MSG_GET_REWARD_DETAIL_BACK')   
end
function AllianceFlagDonateView:onExit( ... )
	-- body
	 --registerScriptObserver(self, 'MSG_GET_REWARD_DETAIL_BACK')
end
function AllianceFlagDonateView:onClickClose( ... )
	-- body
	
   PopupViewController:call("removePopupView", self)
end

return AllianceFlagDonateView