---任务cell
local  KnightTaskCell = class(" KnightTaskCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)

-- local info = {
--    progress = "",
--    target = "",
--    title = "",
--    items = {},--rewardId的奖励
--    state = "",
--    goType = "",
--    goItemId = "",
--    getRewardFunc = function ( ... ),
--    dialog = "",
--    dialogParam = {}
--    	-- body
--    end
-- }



function  KnightTaskCell:create()
	local cell =  KnightTaskCell.new()
	return cell	
end
	
function  KnightTaskCell:ctor()
	 Drequire("game.knightActivity.task.KnightTaskCell_ui"):create(self)
end


function  KnightTaskCell:refreshCell(info , idx)
	
	  self.info = info
	  local progress = tonumber(info.progress) 
	  local target = tonumber(info.target)
	  local text = getLang(info.dialog,unpack(info.dialogParam)) .. " "..getLang("681955",info.addScore)
	  self.ui.m_labelTitle:setString(text)
	  self.ui.m_countLabel:setString(getLang("133266",info.progress,info.target))
       
	   self.ui:setTableViewDataSource("m_listTableView", info.items)
	   local  state = tonumber(info.state)
	  
	   self.ui.m_getButton:setEnabled(progress >= target and state == 0)
       self.ui.m_getButton:setVisible(progress >= target)
       self.ui.m_gotoBtn:setVisible(progress < target)
       local buttonStr =  state == 1 and "140238" or "138029"

	   CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang(buttonStr))
      
end


function  KnightTaskCell:onGetButtonClick()
    self.ui.m_getButton:setEnabled(false)

    self.info:getRewardFunc()
    
end

function  KnightTaskCell:onGotoButtonClick()
    
   
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget( self.info.goType,  self.info.goItemId)
    
end









return  KnightTaskCell
