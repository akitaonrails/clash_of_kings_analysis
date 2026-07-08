--@author:MM
--@author:2017.03.01

--#pre
local Drequire = Drequire
local Dprint = Dprint

--#class
local SampleSubView = class("SampleSubView", function() return PopupBaseView:create() end)

--#field

--#function
function SampleSubView:create()
    local view = SampleSubView.new()
    Drequire("game.sample.SampleSubView_ui"):create(view, 0) --0=有导航栏？1=无导航栏？其他我也唔知。
    --TableView data example，即组建一个array table，然后使用setTableViewDataSource(tableViewName, data)。
    local data = {}
    for i = 1, 10, 1 do
        data[i] = { ["seq"] = tostring(i), }
    end
    view.ui:setTableViewDataSource("m_pTableView6", data)
    return view
end

return SampleSubView

