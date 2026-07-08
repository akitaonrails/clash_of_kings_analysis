

local OLegendComPlayView = class("OLegendComPlayView", cc.Layer)


local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_ComPlayController = require("game.OutlandLegend.playAble.Common.OLegendComPlayController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()

function OLegendComPlayView:create()

    local view = OLegendComPlayView.new()
    Drequire("game.OutlandLegend.playAble.Common.OLegendComPlayView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function OLegendComPlayView:ctor()
    

end


function OLegendComPlayView:initView()
    
    
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(cc.size(self.winSize.width,420))
    self.ui.m_kingItemNode:setVisible(false)
    if OL_ComPlayController.currLevelId == "1023" then
        self.ui.m_kingItemNode:setVisible(true)
        self.itemGen = "56043232"
        self:initItemGen()
    end
    return true
end


function OLegendComPlayView:getViewContentSize()
    return self:getContentSize()
end 

-- 季风城快捷使用情报
function OLegendComPlayView:initItemGen()
    self.ui.m_pNodeItem:removeAllChildren()

    local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.itemGen)
    local tbl  = {}
     
    local equipment = {}
    equipment.itemId = self.itemGen

    if data then 
        equipment.count =  tonumber(data.info.count) 
        equipment.uuid = data.info.uuid
        tbl = {itemId = equipment.itemId,type = 9, num = data.info.count}
        self.ui.m_pLabelNumIntelligence:setString(equipment.count)
    else 
        equipment.count = 0
        tbl = {itemId = equipment.itemId,type = 9, num = 0}
        self.ui.m_pLabelNumIntelligence:setString(0)
    end 
    LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_pNodeItem,64, nil,nil, nil, true)
    self.ui.m_pNodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
end

function OLegendComPlayView:refreshItemNums(itemId)
    if self.itemGen == itemId and self.itemGen ~=  nil then 
        local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.itemGen)
        if data then 
            self.ui.m_pLabelNumIntelligence:setString( tonumber(data.info.count) )
        end 
    end 
end 

function OLegendComPlayView:onButtonUse()
    if OL_BattleController:isEquipedByItem(self.itemGen) then 
        return 
    end 

    local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.itemGen)
    if data then 
        local count = 1
        local cmd = OLegendItemController:getInstance():getItemCmd()
        cmd:useTool(data.info.uuid,data.info.itemId,count)
    end 
  
end 

function OLegendComPlayView:onEnter()
    -- gNotifierCenter:listen("outlandLegend_updateEquipment", self.initItemGen, self)
    gNotifierCenter:listen("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
end 

function OLegendComPlayView:onExit()
    -- gNotifierCenter:ignore("outlandLegend_updateEquipment", self.initItemGen, self)
    gNotifierCenter:ignore("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
end 



-- ---------------------RecommendItemCell-----------------------

-- function RecommendItemCell:create()
	  
--     local view = RecommendItemCell:new()
-- 	utils.getExtendClass( "Template_ui" ):create(view,"OLegendItemCell.ccbi",0,nil,true,nil)
-- 	if view:init() then
-- 		return  view
-- 	end 
	
-- 	return nil 
-- end  

-- function RecommendItemCell:init()

-- 	return true 
-- end 


-- function RecommendItemCell:refreshCell(params)
   
-- 	 self.ui.m_pNodeNum:setVisible(true)
--      self.itemId = params
	
-- 	 --m_numLabel
-- 	 self.ui.m_picNode:removeAllChildren()
--      local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.itemId)
--      local tbl  = {}
--      if data then 
--         tbl = {itemId = data.info.itemId,type = 9, num = data.info.count}
--      else 
--         tbl = {itemId = self.itemId,type = 9, num = 0}
--      end 
	 
--      LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_picNode,108, nil,self.ui.m_numLabel, nil, true)
	 
--      self:setScale(0.6)
-- end 


return OLegendComPlayView