"""緯度経度の無い許可・届出の所在地を geocoder で座標にする。所在地ごとに 1 行。"""

import geocode


def model(dbt, session):
    addresses = dbt.ref("int_food_address").order("address")
    return geocode.geocode([a for (a,) in addresses.fetchall()])
