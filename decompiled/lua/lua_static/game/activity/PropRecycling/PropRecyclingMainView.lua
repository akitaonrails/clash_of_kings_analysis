
local PropRecyclingMainView = class("PropRecyclingMainView",
function()
    return PopupBaseView:create()
end
)

 local PropRecycCtl = require("game.activity.PropRecycling.PropRecyclingController").getInstance()

function PropRecyclingMainView:create(showIndex, onSelectCallback)
    local view = PropRecyclingMainView.new()
    Drequire("game.activity.PropRecycling.PropRecyclingMainView_ui"):create(view, 1)
	if view:initView(showIndex, onSelectCallback) == false then
		return nil
	end
  	return view
end

function PropRecyclingMainView:initView(showIndex, onSelectCallback)
    
     local name1,name2 = PropRecycCtl:getTableName()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_shopBtn,name1)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_furnaceBtn,name2)
    --self.curShowIndex = 1

    self.m_contentNodes = {self.ui.m_listNode1,self.ui.m_listNode2}
	-- 子页实例
	self.m_contentRoots = {}
    self.m_switchPath = { 
        "game.activity.PropRecycling.PropRecyclingShop",
        "game.activity.PropRecycling.PropRecyclingFurnace"
    }
    self:switchGroup(1, true)
    return true
end

function PropRecyclingMainView:toggleIdx( switchIdx )
	
	for i,v in ipairs(self.m_contentNodes) do
		v:setVisible( i == switchIdx )
        
        if self.m_contentRoots[i] then
             self.m_contentRoots[i]:setVisible( i == switchIdx )
        end 
        if  v:isVisible()  then 
            if self.m_contentRoots[i] then
                self.m_contentRoots[i]:onEnter()
            end 
            
        else 
            if self.m_contentRoots[i] then
               self.m_contentRoots[i]:onExit()
            end 
            
        end 
	end
	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
        local t_data = {
            viewSize = self.m_contentNodes[switchIdx]:getContentSize(),
        }
		content_node = Drequire(self.m_switchPath[switchIdx]):create(t_data)
		self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)
		self.m_contentNodes[switchIdx]:addChild(content_node)
	end
end
function PropRecyclingMainView:onOrnamentBtnClick()
    self:switchGroup(1)
end

function PropRecyclingMainView:onGoodsBtnClick()
    self:switchGroup(2)
end

function PropRecyclingMainView:switchGroup(showIndex, isInit)
    if self.curShowIndex ~= nil and self.curShowIndex == showIndex then 
        return
    end
    if not isInit then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    end
    self.curShowIndex = showIndex
   
    self.ui.m_shopBtn:setEnabled(self.curShowIndex == 2)
    self.ui.m_furnaceBtn:setEnabled(self.curShowIndex == 1)
    self:toggleIdx(showIndex)
end


function PropRecyclingMainView:onExit()

    -- dump("关闭PropRecyclingMainView")
end


function PropRecyclingMainView:onEnter()
    
  
    -- dump("关闭PropRecyclingMainView")
end



return PropRecyclingMainView