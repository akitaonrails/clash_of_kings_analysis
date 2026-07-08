local AlchemyModelStarView = class("AlchemyModelStarView",function()
    return PopupBaseView:create() 
end)

function AlchemyModelStarView:create(modelInfo)
    local view = AlchemyModelStarView.new()
    Drequire("game.workShop.AlchemyModelStarView_ui"):create(view,0)
    if view:initView(modelInfo) then
        return view
    end
end

function AlchemyModelStarView:initView(modelInfo)
    local function TouchEvent(eventType,x,y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true) 

    self.ctl = require("game.workShop.AlchemyHouseController").getInstance()
    for i=1,3 do
        self.ui["img_starL"..i]:setVisible(false)
        self.ui["img_starR"..i]:setVisible(false)
    end
    self.ui.m_progressBG:setScaleX(0.01)
    self.m_info = modelInfo
    dump(self.m_info,"hxq self,m_info is ")
    self:setModelInfo()
    return true
end

function AlchemyModelStarView:setModelInfo()
    local process = self.m_info.convcs or 0
    local needExp = tonumber(self.m_info.needExp) or 0 
    local starNum = self.m_info.star    
    if starNum < 3 then
        local scale = process/needExp
        self.ui.m_progressBG:setScaleX(math.min(scale,1))
        self.ui.m_progressLabel:setString(process.."/"..needExp)
    else
        self.lock = true
        self.ui.m_progressLabel:setString("max")
        self.ui.m_progressBG:setScaleX(1)
        self.ui.img_arrow:setVisible(false)
        self.ui.node_star:setPositionX(-45)
        self.ui.node_star2:setVisible(false)
    end
    local goodsId = self.m_info.goodsId
    CCCommonUtilsForLua:call("createGoodsIcon", tonumber(goodsId), self.ui.m_iconNode, CCSizeMake(80, 80))
    -- local desc = CCCommonUtilsForLua:getPropByIdGroup("goods",goodsId,"description")
    -- self.ui.m_tipsLabel:setString(getLang(desc))
    
    local name = self.m_info.vlaue_dialog
    local value = self.m_info.intensify_vlaue or ""
    self.ui.m_propName:setString(getLang(name,value))
    self.ui.m_currentProp:setString(getLang(name,value))
    
    for i=1,starNum do
        self.ui["img_starL"..i]:setVisible(true)
        self.ui["img_starR"..i]:setVisible(true)
    end

    if starNum < 3 then
        self.ui["img_starR"..(starNum+1)]:setVisible(true)
        local nextKey = self.m_info.type.."_"..self.m_info.color.."_"..self.m_info.star + 1
        local nextInfo = self.ctl:getModelXMLDataByKey(nextKey)
        self.ui.m_nextProp:setString(getLang(nextInfo.vlaue_dialog,nextInfo.intensify_vlaue))
    end
end

function AlchemyModelStarView:onEnter()
    --清空上一次的记录
    CCSafeNotificationCenter:postNotification("msg.AlchemyHouseView.recordIndex")
end

function AlchemyModelStarView:onExit()

end


function AlchemyModelStarView:onTouchBegan(x,y)
    self.onTouch = false
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.onTouch = true
    end
    return true
end

function AlchemyModelStarView:onTouchMoved(x,y)
end

function AlchemyModelStarView:onTouchEnded(x,y)
    if not self.onTouch and not isTouchInside(self.ui.m_touchLayer,x,y) then
        self:closeSelf()
    end
end

function AlchemyModelStarView:onRefreshView()
    
end

function AlchemyModelStarView:onClickUseTool()
    if not self.lock then
        if self.m_info.index then
            CCSafeNotificationCenter:postNotification("msg.AlchemyHouseView.recordIndex",CCInteger:create(self.m_info.index))
        end
        local view = Drequire("game.workShop.AlchemyHouseUseToolView"):create(self.m_info)
        PopupViewController:addPopupInView(view)
        self:closeSelf()
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("101752"))        
    end
end

return AlchemyModelStarView
