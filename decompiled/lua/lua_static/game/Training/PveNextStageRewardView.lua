

local PveStageRewardCell = class("PveStageRewardCell", 
    function() 
        return cc.TableViewCell:create()
    end
)

function PveStageRewardCell:create(data)
    local cell = PveStageRewardCell.new()
    if cell:init(data) == true then 
        return cell
    end
    return nil 
end

function PveStageRewardCell:init( data )
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
   ccbiURL = "ccbi/PveStageRewardCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveStageRewardCell loadccb error")
        return false
    end

    MyPrint("PveStageRewardCell:initBase")
    local tmp = string.split(data,";")
    local itemid = tmp[1]
    local num = tmp[2]
    local icon =  CCCommonUtilsForLua:getPropByIdGroup("goods",itemid, "icon")..".png"
    local name =  CCCommonUtilsForLua:getPropByIdGroup("goods",itemid, "name") 
    MyPrint(" PveStageRewardCell = ",itemid,"num",num)
    self:addChild(nodeccb)  
    self.m_icon:setSpriteFrame(icon)
    -- local icon_spr = CCLoadSprite:call("createSprite",icon)
    -- self.m_iconNode:addChild(icon_spr)
    self.m_infoTTF:setString(getLang(name))
    self.m_numTTF:setString("X"..tostring(num))
    return true
end


local PveNextStageRewardView = class("PveNextStageRewardView", 
    function() 
        return PopupBaseView:create() 
    end
)

PveNextStageRewardView.__index = PveNextStageRewardView

local PveController = require("game.Training.PveController")
local PveDataController = require("game.Training.PveDataController")
function PveNextStageRewardView:create()
    MyPrint("-------call PveNextStageRewardView:create -----")
    local view = PveNextStageRewardView.new()
     Drequire("game.Training.PveNextStageRewardView_ui"):create(view,1)
    if view:initBase() == true then
        return view
    end
    return nil
end

function PveNextStageRewardView:initBase() 
    if self:init(true, 0) == false then
        return false    
    end
  --  local winSize = cc.Director:getInstance():getIFWinSize()
  --  self:setContentSize(winSize)
    self:setIsHDPanel(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 3, true)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton,getLang("105260"))
    self.ui.m_Tittlelbl2:setString(getLang("4502067"))
    self.ui.m_nextLbl:setString(getLang("4502048"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("105260")) 

    self.ui.m_topNode:setVisible(false)

    local xmlData = CCCommonUtilsForLua:getGroupByKey("test_hero_preview")
    dump(xmlData,"xmlData")
    local max = self:getSize(xmlData)
    local now = PveDataController:getInstance().period
    if tonumber(now)  >= max then 
        --显示文本并返回
        LuaController:flyHint("","",getLang("4502068"))
        return false
    end
    local data = nil 
    for k,v in pairs(xmlData)  do
        if tonumber(now) + 1 == tonumber(v.stage) then 
            data = v 
        end 
    end
   
    self.m_data = string.split(data.reward,"|")
    dump(self.m_data,"PveNextStageRewardView reward base")
    self:refreshListViewDown()
    return true
end

function PveNextStageRewardView:onOkButtonClick()
    PopupViewController:call("removePopupView",self)
end


function PveNextStageRewardView:refreshListViewDown(  )
    

    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

     local list_size = self.ui.m_listNode:getContentSize()
    self.m_tabView = require("game.utility.TableViewMultiCol").new(list_size)
    self.m_tabView:setDelegate(delegate)
    self.m_tabView:setDirection(kCCScrollViewDirectionVertical)
    self.m_tabView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.ui.m_listNode:addChild(self.m_tabView)
    self.m_tabView:reloadData()
    self.m_tabView:setPosition(cc.p(0, 0))
end


function PveNextStageRewardView:gridAtIndex(table, idx)
    local size = self:getSize(self.m_data)
    MyPrint("size ==",size)
    if idx >= size then 
        return nil
    end
    local data  = self.m_data[idx + 1]
    local cell = PveStageRewardCell:create(data)
    return cell
end

function PveNextStageRewardView:numberOfCellsInTableView(table)
    return self:getSize(self.m_data)
end

function PveNextStageRewardView:numberOfCellsInBoxTableView(table)
    return 1
end

function PveNextStageRewardView:numberOfGridsInCell(multiTable)
    return 1
end

function PveNextStageRewardView:gridSizeForTable(table)
        return 530, 85
end
function PveNextStageRewardView:getSize(table )
    dump(table,"PveController:getTableSize")
    local size = 0
    if table == nil then 
        return 0
    end
    for k , v in pairs(table) do 
        size = size + 1
    end
    return size 
end
return PveNextStageRewardView
