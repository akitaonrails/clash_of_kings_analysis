

local KingBiographyAllInfoView = class("KingBiographyAllInfoView",
function()
    return PopupBaseView:create()
end
)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function KingBiographyAllInfoView:ctor(data)
    utils.getExtendClass( "Template_ui" ):create(self,"KingBiographyAllInfoView.ccbi",0,nil,true,{"onCloseClick"})
	if self:initView(data) == false then
		return nil
	end
  	return view
end

function KingBiographyAllInfoView:initView(data)
    self.ui.m_title:setString(getLang("10010048"))
    self.data = data

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)

    self:initTableView()
    self:setTableViewDataSource("m_list", data)
    return true
end


function KingBiographyAllInfoView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_list", 
		"game.activity.KingBiography.KingBiographyAllInfoCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        20, "KingBiographyAllInfoCell")
end

function KingBiographyAllInfoView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function KingBiographyAllInfoView:onCloseClick()
    self:call("closeSelf")
end

function KingBiographyAllInfoView:onTouchBegan( x,y )
    if touchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end
function KingBiographyAllInfoView:onTouchMoved( x,y )
    
end
function KingBiographyAllInfoView:onTouchEnded( x,y )
    if (not touchInside(self.ui.m_touchLayer, x, y)) and (not self.onTouch) then
        self:call("closeSelf")
    end
end

return KingBiographyAllInfoView