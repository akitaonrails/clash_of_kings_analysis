
local PveHeroListCell = class("PveHeroListCell", 
	function() 
		return cc.TableViewCell:create()
	end
)

PveHeroListCell.__index = PveHeroListCell

function PveHeroListCell:create(data)
	MyPrint("-------call PveHeroListCell:create -----")
	local view = PveHeroListCell.new()
	if view:initBase(data,type) == true then
		return view
	end
	return nil
end

function PveHeroListCell:initBase(data) 
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/PveHeroListCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveHeroListCell loadccb error")
        return false
    end

    MyPrint("PveHeroListCell:initBase")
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

function PveHeroListCell:setInfo( data )
    self.id = data.id
    local title  = CCCommonUtilsForLua:getPropByIdGroup("general_base",self.id, "name")
    local picName = CCCommonUtilsForLua:getPropByIdGroup("general_base",self.id, "pic")..".png"
    local desc  = CCCommonUtilsForLua:getPropByIdGroup("general_base",self.id, "desc")
    local level = string.format("Lv.%d",data.level) 
    -- local add  = string.format("%d%%",tonumber(data.addRate) * 100)
    MyPrint(" tittle  id ",tittle,"getLang(title)" ,getLang(title)) 
    local type = data.type
    self.m_nameLabel1:setString(getLang(title))
    local headIcon = CCLoadSprite:call("createSprite", picName)
    headIcon:setScale(0.5)
    headIcon:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_headNode:removeAllChildren()
    self.m_headNode:addChild(headIcon)   
    self.m_lvLabel2:setString(level)

    local w = self.m_nameLabel1:getContentSize().width
    self.m_lvLabel2:setPositionX(w + self.m_lvLabel2:getPositionX() )

    local PveDataController = require("game.Training.PveDataController")
    local queueInfo = PveDataController.getInstance():getQueueInfoById(self.id)
    if queueInfo then
        self.m_soldiersLabel1:setString(getLang("4502011",queueInfo.maxLeadLimit)) -- 出征总数量{0}
        self.m_addLabel1:setString(getLang("4502082",queueInfo.leadLimit)) -- 剩余可出征数量:{0}

        --self.m_soldiersLabel1:setString(queueInfo.maxLeadLimit)
        --self.m_addLabel1:setString(queueInfo.leadLimit)
    end
end


function PveHeroListCell:onEnter( ... )

end

function PveHeroListCell:onExit( ... )
    -- CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgrefreshLevelNode")  
end


return PveHeroListCell