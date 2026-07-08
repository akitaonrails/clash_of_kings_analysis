--国王大厅 兑换物资cell
local  KingRightsExchangeCell = class(" KingRightsExchangeCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)
function  KingRightsExchangeCell:create()
	local cell =  KingRightsExchangeCell.new()
	return cell	
end
	
function  KingRightsExchangeCell:ctor()
     Drequire("game.kingrights.KingRightsExchangeCell_ui"):create(self)
     self:registerTouch()
end

function KingRightsExchangeCell:registerTouch( ... )
    -- body
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
           return self:onTouchBegan(x,y)
        elseif eventType ==  "moved" then
            self:onTouchMoved(x,y)
        elseif eventType == "ended" then
            self:onTouchEnd(x,y)
        end 
    end   
    self.ui.m_touchLayer:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_touchLayer:setTouchEnabled(true)
     self.ui.m_touchLayer:setSwallowsTouches(false)  
  end
function KingRightsExchangeCell:onTouchBegan(x,y)
    -- body
    self.curTouchPoint = cc.p(x,y)
    self.curTouchTag = 0
    if  self.ui.m_touchLayer:isVisible(true)  then
      
        for i = 1,  #self.infos do
            if  touchInside(self.ui["m_hintNode"..i], x, y) then
                self.curTouchTag = i
                self.ui["m_nameBGSpr"..i]:setScale(1.2)
                return true
                
            end
        end
    end 
    return false		

end
function KingRightsExchangeCell:onTouchMoved(x,y)
    if math.abs(x - self.curTouchPoint.x) > 30  or  math.abs(y - self.curTouchPoint.y) > 30 then
        if  self.ui["m_nameBGSpr"..self.curTouchTag] then
           self.ui["m_nameBGSpr"..self.curTouchTag]:setScale(1)
           self.curTouchTag = 0
        end
    end
end

function KingRightsExchangeCell:onTouchEnd(x,y)
    if type(x) == "table" or  type(y) == "table" then return end
    if self.ui["m_nameBGSpr"..self.curTouchTag] then
        self.ui["m_nameBGSpr"..self.curTouchTag]:setScale(1)
    end
    if math.abs(x - self.curTouchPoint.x) > 30  or  math.abs(y - self.curTouchPoint.y) > 30 then
        return
    end
    if self.curTouchTag > 0 and  touchInside(self.ui["m_hintNode"..self.curTouchTag], x, y) then
        local playerInfo = GlobalData:call("getPlayerInfo")
        local yinBiGongXian =  playerInfo:getProperty("yinBiGongXian")
        local info = self.infos[self.curTouchTag]
        if yinBiGongXian < info.cost then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("146383"))
            return
        end
        local url  =  CCCommonUtilsForLua:call("getIcon", tostring(info.itemId))
        local name = getLang(CCCommonUtilsForLua:call("getPropById", info.itemId, "name"))
        local desc = getLang(CCCommonUtilsForLua:call("getPropById", info.itemId, "description"))
        local color =  tonumber(CCCommonUtilsForLua:call("getPropById", info.itemId, "color"))
        local p = self.ui["m_picNode"..self.curTouchTag]:convertToWorldSpace(cc.p(0, 0))
        local handler = self:registerHandler(function (pObj)
            -- body
            self:onbuy(pObj,self.infos[self.curTouchTag])
        end) 
        local dialog = StoreBuyConfirmDialog:call("showForLua2", url, name, desc, info.cost, color, handler, p, -2)
        if dialog then
            local maxNum = math.floor(yinBiGongXian/info.cost)
            maxNum = math.max(1, maxNum)
            dialog:call("showSliderBar", maxNum)
        end
    end
   
end


function KingRightsExchangeCell:onbuy(pObj,info) 
    local num = 1
    if (pObj) then
        local cInt = tolua.cast(pObj, "CCInteger")
        if (cInt) then
            num = cInt:getValue()
            info.reqExchange(info.id,num,function (tbl,dict)
                -- body
                 if tbl.infoDic.id == info.id then
                    ToolController:call("retKingDomExchange", dict)
                  end
             end)
            
            PopupViewController:call("removeLastPopupView")
        end
    end
end
function  KingRightsExchangeCell:refreshCell(infos , idx)
	 self.infos = infos
     for i = 1, 3 do
         -- body
         local info = infos[i]
          self.ui["m_upnode"..i]:setVisible(info ~= nil )
          self.ui["m_downnode"..i]:setVisible(info ~= nil )
          if  info then
              self.ui["m_nameText"..i]:setString(getLang(CCCommonUtilsForLua:call("getPropById", info.itemId, "name")))
              self.ui["m_priceText"..i]:setString(CC_CMDITOA(info.cost))
              self.ui["m_picNode"..i]:removeAllChildren()
             
              CCCommonUtilsForLua:call("createGoodsIcon", tonumber(info.itemId),  self.ui["m_picNode"..i], CCSizeMake(130, 130))
          end
     end
end




return  KingRightsExchangeCell
