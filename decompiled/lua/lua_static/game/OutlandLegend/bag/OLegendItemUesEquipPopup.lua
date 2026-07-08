
--目前只针对体力进行 后续可做区分
local OLegendItemUesEquipPopup = class("OLegendItemUesEquipPopup",PopupBaseView)
local OLegendBattleEffectCell = require("game.OutlandLegend.battle.OLegendBattleEffectCell")

function OLegendItemUesEquipPopup:create(params)
    local view = OLegendItemUesEquipPopup.new()
    Drequire("game.OutlandLegend.bag.OLegendItemUesEquipPopup_ui"):create(view, 0)
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function OLegendItemUesEquipPopup:initView(data)
    self.m_data = data
	self.ui.m_pLabelTittle:setString(getLang("52903190"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("119002"))
	self.ui.m_pLabelName:setString(getLang("52903011"))    
	if data then
		local tbl = {itemId = data.info.itemId, type = 47, num = data.info.count}
		LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_iconSpNode, 90, nil, nil, nil, true)
		local tool = OLegendItemController:getInstance():getItemModle():getItemById(data.info.itemId)
		if tool then
			self.ui.m_iconNumLabel:setString("x"..tool.info.count)
		end
		
		local model = OLegendItemController:getInstance():getItemModle()
		local config = model:getItemConfig(data.info.itemId)
		self.ui.m_toolNameLab:setString(getLang(config.name))
		self.ui.m_pLabelDes:setString(getLang(config.desc))

		local scrollLayerSize = self.ui.m_pLayer20:getContentSize()
		local scrollview = tolua.cast(self.ui.m_pScrollView21, "cc.ScrollView")
		scrollview:setContentSize(self.ui.m_pLabelDes:getContentSize())
		scrollview:setContentOffset(ccp(0, scrollLayerSize.height - self.ui.m_pScrollView21:getContentSize().height))

		local typename = OLegendItemController:getInstance():getItemTypeName(tonumber(config.type))
		self.ui.m_pLabelType:setString(getLang(typename))
		
		local canUse = OLegendItemController:getInstance():checkItemCanUse(config)
		self.ui.m_useBtn:setEnabled(canUse)
	end
	
	self:registerTouch()
    self:initEffect()
    return true
end

function OLegendItemUesEquipPopup:onTouchBegan( x,y )
    return true  
end 

function OLegendItemUesEquipPopup:onTouchEnded(x, y)
	if not touchInside(self.ui.m_pLayerTouch, x, y) then
        self:call("closeSelf")
    end
end 

function OLegendItemUesEquipPopup:onTouchMoved(x, y)
end

function OLegendItemUesEquipPopup:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else 
            return self:onTouchEnded(x, y)  
        end
     end
     self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self:registerScriptTouchHandler(touchHandle)
     self:setTouchEnabled(true)
end

function OLegendItemUesEquipPopup:initEffect()
	local tbl = OLegendItemController:getInstance():getEffectList(self.m_data.info.itemId)
	if #tbl < 1 then
		return
	end
    local size = self.ui.m_attributeNode:getContentSize()
	local count = #tbl
	local offset = 640/(count+1)
	local startPosX = 640*0.5-offset
	for idx = 1,count do
		local effectNode = OLegendBattleEffectCell:create(tbl[idx])
		local x = -startPosX+offset*(idx-1)+210
		effectNode:setPositionX(x)
		self.ui.m_attributeNode:addChild(effectNode)
	end
end 

function OLegendItemUesEquipPopup:onButtonUse()
	self.ui.m_useBtn:setEnabled(false)
	local count = 1
	local cmd = OLegendItemController:getInstance():getItemCmd()
	cmd:useTool(self.m_data.info.uuid,self.m_data.info.itemId,count)
end

function OLegendItemUesEquipPopup:onButtonClose()
	self:call("closeSelf")
end 

return OLegendItemUesEquipPopup