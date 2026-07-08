
local PveNpcArmyCardCell = class("PveNpcArmyCardCell", 
	function() 
		return cc.TableViewCell:create()
	end
)

PveNpcArmyCardCell.__index = PveNpcArmyCardCell

local PveController = require("game.Training.PveController")
function PveNpcArmyCardCell:create(data)
	MyPrint("-------call PveNpcArmyCardCell:create -----")
	local view = PveNpcArmyCardCell.new()
	if view:initBase(data) == true then
		return view
	end
	return nil
end

function PveNpcArmyCardCell:initBase(data) 
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/PveNpcDetailCell3.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveNpcArmyCardCell loadccb error")
        return false
    end

    MyPrint("PveNpcArmyCardCell:initBase")
    self:addChild(nodeccb)
  
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
     self:registerScriptHandler(onNodeEvent)
     self:setInfo(data)
    return true
end

function PveNpcArmyCardCell:setInfo( data )
    self.m_data =  string.split(data,";")
    self.id = self.m_data[1]
    self.num = self.m_data[2]
    self.star = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", self.m_data[1], "level")
    local tittle  = CCCommonUtilsForLua:getPropByIdGroup("arms",self.id, "name")
    --local picName = CCCommonUtilsForLua:getPropByIdGroup("arms",self.id, "icon")..".png"
    local picName = ArmyController:call("getArmyIconById", self.id)
    --dump(data,"PveNpcArmyCardCell data")
    -- local level = string.format("Lv.%d",data.level) 
    -- local type = data.type
    -- self.m_nameLabel:setString(getLang(title))
    --MyPrint("@@ PveNpcArmyCardCell ",picName,"self.star",self.star)
    local headIcon = CCLoadSprite:call("createSprite", picName)
    headIcon:setScale(0.5)
    headIcon:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_sHeadNode:removeAllChildren()
    self.m_sHeadNode:addChild(headIcon)
    self.m_nameLabel:setString(getLang(tittle))
    self.m_numLabelArm:setString(self.num)
    if tonumber(self.star) == 0 then 
        self.star = 1
    end

    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(self.star))
    local parent = self.m_sLvSprite:getParent()
    parent:addChild(pic1) 

    pic1:setPositionY(self.m_sLvSprite:getPositionY())
    self.m_sLvSprite:setVisible(false)
end


function PveNpcArmyCardCell:onEnter( ... )

end

function PveNpcArmyCardCell:onExit( ... )
    
end


-----------------------------------------------------------------------------------------------
PveNpcLabelCell = class("PveNpcLabelCell", 
    function() 
        return cc.TableViewCell:create()
    end
)

PveNpcLabelCell.__index = PveNpcLabelCell
function PveNpcLabelCell:create(data)
    MyPrint("-------call PveNpcLabelCell:create -----")
    local view = PveNpcLabelCell.new()
    if view:initBase(data) == true then
        return view
    end
    return nil
end

function PveNpcLabelCell:initBase(data) 
    dump(data,"PveNpcLabelCell data")
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/PveNpcDetailCell4.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveNpcLabelCell loadccb error")
        return false
    end

    MyPrint("PveNpcLabelCell:initBase")
    self:addChild(nodeccb)
  
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
     self:registerScriptHandler(onNodeEvent)
     self:setInfo(data)
    return true
end

function PveNpcLabelCell:setInfo( data )
    self.m_data =  string.split(data,";")
    self.id = self.m_data[1]
    self.num = self.m_data[2]
    self.m_addLabel1:setString(_lang_1(self.id, self.num ))
    MyPrint("PveNpcLabelCell buff_show",self.id,"num ",self.num)
end


function PveNpcLabelCell:onEnter( ... )

end

function PveNpcLabelCell:onExit( ... )
    
end

return PveNpcArmyCardCell