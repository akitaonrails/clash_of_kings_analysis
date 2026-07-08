
local ActivityMapleStoryPropertyDlgNew = class("ActivityMapleStoryPropertyDlgNew",
    function()
        return PopupBaseView:create()
    end
)
ActivityMapleStoryPropertyDlgNew.__index = ActivityMapleStoryPropertyDlgNew

local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()

local function adaptLabel(label1, label2)
    local px, py = label1:getPosition()
    local lblSize = label1:getContentSize()
    label2:setPosition(cc.p(px+lblSize.width, py))
end

function ActivityMapleStoryPropertyDlgNew:create(params1, params2,editInfo)
    local view = ActivityMapleStoryPropertyDlgNew.new()
    Drequire("game.activity.MapleStory.ActivityMapleStoryPropertyDlgNew_ui"):create(view)
    if view:initView(params1, params2,editInfo) then
        return view
    end
    return ret
end



function ActivityMapleStoryPropertyDlgNew:initView(params1,params2,editInfo)
    self.arrEffect1 = params1.arrEffect
    self.arrEffect2 = params2
    local title = params1.title
    self.ui.m_pLabelNoEffect:setVisible(false)
    self.ui.m_pLabelNoEffect:setString(getLang("52792768"))
    self.ui.m_pLabelNoEffect1:setString(getLang("52792768"))
    self.ui.m_pLabelNoEffect3:setString(getLang("52792768"))
    
    self.ui.m_titleLabel:setString(getLang("102136"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab1, getLang("52792718"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab2, getLang("52792719"))
    
   self.adventureConfig =  ActivityMapleStoryConfig:getAdventureConfig()
   self.ui.m_pLabelTLevel:setString(getLang("52792717"))
   self.ui.m_pLabelEffectTittle:setString(getLang("52792781"))
   self.ui.m_pLabelEffectNextTittle:setString(getLang("52792782"))
    
    self.mapCfg = ActivityMapleStoryConfig:getMapConfig(editInfo.configId)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end


    self.ui.m_pLabelLevel:setString(" "..editInfo.level)
    adaptLabel(self.ui.m_pLabelTLevel, self.ui.m_pLabelLevel)
    local tagLevel = tonumber(editInfo.level) + 5
   
    self.arrEffect3 = {}

    for index = tonumber(editInfo.level) + 1,tagLevel do
        local  data = self.adventureConfig[self.mapCfg.level_id][tostring(index)]
        local  tmpIndex = 0 
        if data then
            
            for m,n  in pairs(data) do
                
                if  tmpIndex == 0 then
                    table .insert( self.arrEffect3,{level = index,name = m ,value = n})
                else 
                    table .insert( self.arrEffect3,{name = m ,value = n})
                end 
               

                tmpIndex = tmpIndex + 1
            end 
        end 
    end 
        
    self.ui:setTableViewDataSource("m_tableView1", self.arrEffect1)
    self.ui:setTableViewDataSource("m_tableView2", self.arrEffect2)
    self.ui:setTableViewDataSource("m_tableView3", self.arrEffect3)

    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
 
	self:onBtnTab1Click()
    return true
end

function ActivityMapleStoryPropertyDlgNew:setCloseCallback(callback)
    -- body
    self.m_callback = callback
end

function ActivityMapleStoryPropertyDlgNew:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function ActivityMapleStoryPropertyDlgNew:onBtnTab1Click()
    if self.m_tab == 1 then 
        return
    end
    self:updateTabView(1)
end

function ActivityMapleStoryPropertyDlgNew:onBtnTab2Click()
    if self.m_tab == 2 then 
        return
    end
    self:updateTabView(2)
end

function ActivityMapleStoryPropertyDlgNew:onEnter()
    
end

function ActivityMapleStoryPropertyDlgNew:onExit()
   if self.m_callback then
    self.m_callback()
   end
end

function ActivityMapleStoryPropertyDlgNew:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function ActivityMapleStoryPropertyDlgNew:onTouchMoved(x, y)
    self.touchedInView = false
end

function ActivityMapleStoryPropertyDlgNew:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_sprBg, x, y) then 
        self:onCloseButtonClick()
    end
end

function ActivityMapleStoryPropertyDlgNew:updateTabView(tab)
	self.m_tab = tab;
	self.ui.m_btnTab1:setEnabled(self.m_tab ~= 1)
	self.ui.m_btnTab2:setEnabled(self.m_tab ~= 2)

    self.ui.m_contentNode1:setVisible(self.m_tab == 1)
    self.ui.m_contentNode2:setVisible(self.m_tab == 2)

  
    
    self.ui.m_pLabelNoEffect:setVisible(false)
    self.ui.m_pLabelNoEffect1:setVisible(false)
    self.ui.m_pLabelNoEffect3:setVisible(false)
    if self.m_tab == 1   then
        self.ui.m_pLabelNoEffect1:setVisible(#self.arrEffect1 == 0)
        self.ui.m_pLabelNoEffect3:setVisible(#self.arrEffect3 == 0)
    elseif self.m_tab == 2 and #self.arrEffect2 == 0 then
        self.ui.m_pLabelNoEffect:setVisible(true)
    end 
end

return ActivityMapleStoryPropertyDlgNew

